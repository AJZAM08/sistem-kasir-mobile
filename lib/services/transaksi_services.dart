import 'package:sqflite/sqflite.dart';
import 'package:zoom_cashier/database/db_helper.dart';
import 'package:zoom_cashier/database/db_constants.dart';
import 'package:zoom_cashier/model/transaksi_model.dart';

class TransaksiServices {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final String _tableName = 'transaksi';

  Future<Database> get _db async => await _databaseHelper.database;

  Future<int> createTransaksi(Transaksi transaksi) async {
    final db = await _db;
    return await db.insert(_tableName, transaksi.toJson());
  }

  Future<Transaksi?> getTransaksiById(int id) async {
    final db = await _db;
    final maps = await db.query(_tableName, where: 'id = ?', whereArgs: [id]);
    return maps.isNotEmpty ? Transaksi.fromJson(maps.first) : null;
  }

  Future<Transaksi?> getTransaksiAktifByMejaId(int mejaId) async {
    final db = await _db;
    final maps = await db.query(
      _tableName,
      where: 'meja_id = ? AND waktu_selesai IS NULL',
      whereArgs: [mejaId],
      limit: 1,
    );
    return maps.isNotEmpty ? Transaksi.fromJson(maps.first) : null;
  }

  Future<bool> hasActiveTransactions(int shiftId) async {
    final db = await _db;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $_tableName WHERE shift_id = ? AND waktu_selesai IS NULL',
      [shiftId],
    );
    final count = Sqflite.firstIntValue(result) ?? 0;
    return count > 0;
  }

  Future<int> updateTransaksiWaktuSelesai(int id, DateTime waktuSelesai) async {
    final db = await _db;
    return await db.update(
      _tableName,
      {'waktu_selesai': waktuSelesai.toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Fungsi gabungan untuk mendapatkan total penjualan dengan filter opsional
  Future<double> getTotalPenjualan({
    required int shiftId,
    String? metodeBayar, // 'tunai', 'qris', atau null untuk semua
    bool excludeCompliment = false,
  }) async {
    final db = await _db;
    
    List<String> conditions = ['shift_id = ?', 'waktu_selesai IS NOT NULL'];
    List<dynamic> args = [shiftId];

    if (metodeBayar != null) {
      conditions.add('metode_bayar = ?');
      args.add(metodeBayar);
    }

    if (excludeCompliment) {
      conditions.add('grand_total > 0');
    }

    final column = metodeBayar == DbConstants.metodeTunai ? 'nominal_bayar' : 'grand_total';
    final whereClause = conditions.join(' AND ');

    final result = await db.rawQuery(
      'SELECT SUM($column) as total FROM $_tableName WHERE $whereClause',
      args,
    );

    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<double> getTotalCompliment(int shiftId) async {
    final db = await _db;
    final result = await db.rawQuery(
      'SELECT SUM(total_sewa) as total FROM $_tableName WHERE shift_id = ? AND grand_total = 0 AND waktu_selesai IS NOT NULL',
      [shiftId],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<int> updateTransaksiBilling({
    required int id,
    required double totalSewa,
    required double diskon,
    required double pajak,
    required double grandTotal,
    required MetodeBayar metodeBayar,
  }) async {
    if (grandTotal < 0) {
      throw Exception('Grand total tidak boleh negatif');
    }

    final db = await _db;
    final metodeBayarString = metodeBayar == MetodeBayar.tunai 
        ? DbConstants.metodeTunai 
        : DbConstants.metodeQris;

    return await db.update(
      _tableName,
      {
        'total_sewa': totalSewa,
        'diskon': diskon,
        'pajak': pajak,
        'grand_total': grandTotal,
        'metode_bayar': metodeBayarString,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Transaksi>> getTransaksi({
    int? shiftId,
    int? userId,
    DateTime? tanggal,
    DateTime? startDate,
    DateTime? endDate,
    MetodeBayar? metodeBayar,
  }) async {
    final db = await _db;
    String? whereClause;
    List<dynamic>? whereArgs;

    if (shiftId != null || userId != null || tanggal != null || 
        (startDate != null && endDate != null) || metodeBayar != null) {
      List<String> conditions = [];
      whereArgs = [];

      if (shiftId != null) {
        conditions.add('shift_id = ?');
        whereArgs.add(shiftId);
      }
      if (userId != null) {
        conditions.add('user_id = ?');
        whereArgs.add(userId);
      }
      if (tanggal != null) {
        final start = DateTime(tanggal.year, tanggal.month, tanggal.day);
        final end = start.add(Duration(days: 1));
        conditions.add('waktu_mulai >= ? AND waktu_mulai < ?');
        whereArgs.add(start.toIso8601String());
        whereArgs.add(end.toIso8601String());
      }
      if (startDate != null && endDate != null) {
        conditions.add('waktu_mulai BETWEEN ? AND ?');
        whereArgs.add(startDate.toIso8601String());
        whereArgs.add(endDate.toIso8601String());
      }
      if (metodeBayar != null) {
        conditions.add('metode_bayar = ?');
        whereArgs.add(metodeBayar == MetodeBayar.tunai ? DbConstants.metodeTunai : DbConstants.metodeQris);
      }

      whereClause = conditions.join(' AND ');
    }

    final maps = await db.query(
      _tableName,
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'waktu_mulai DESC',
    );

    return maps.map((map) => Transaksi.fromJson(map)).toList();
  }

  Future<int> updateTransaksi(Transaksi transaksi) async {
    final db = await _db;
    return await db.update(
      _tableName,
      transaksi.toJson(),
      where: 'id = ?',
      whereArgs: [transaksi.id],
    );
  }

  Future<int> deleteTransaksi(int id) async {
    final db = await _db;
    return await db.delete(_tableName, where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, dynamic>?> getTransaksiWithDetailsById(int id) async {
    final db = await _db;
    final result = await db.rawQuery('''
      SELECT 
        t.*,
        m.nomor_meja,
        m.tipe_meja,
        u.name as nama_kasir
      FROM transaksi t
      JOIN meja m ON t.meja_id = m.id
      JOIN users u ON t.user_id = u.id
      WHERE t.id = ?
    ''', [id]);

    return result.isNotEmpty ? result.first : null;
  }
}