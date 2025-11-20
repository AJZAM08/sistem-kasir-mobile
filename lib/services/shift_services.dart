import 'package:sqflite/sqflite.dart';
import 'package:zoom_cashier/database/db_helper.dart';
import 'package:zoom_cashier/database/db_constants.dart';
import 'package:zoom_cashier/model/shift_model.dart';

class ShiftServices {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final String _tableName = 'shift';

  Future<Database> get _db async => await _databaseHelper.database;

  Future<int> bukaShift(int userId, double saldoAwal, JenisShift jenisShift) async {
    final db = await _db;
    final shift = Shift(
      userId: userId,
      jenisShift: jenisShift,
      waktuMulai: DateTime.now(),
      saldoAwal: saldoAwal,
      status: DbConstants.shiftAktif,
    );
    return await db.insert(_tableName, shift.toJson());
  }

  Future<int> tutupShift(int shiftId, double saldoAkhirFisik, double totalPenjualanSistem) async {
    final db = await _db;
    final selisihKas = saldoAkhirFisik - totalPenjualanSistem;
    return await db.update(
      _tableName,
      {
        'waktu_selesai': DateTime.now().toIso8601String(),
        'saldo_akhir_fisik': saldoAkhirFisik,
        'total_penjualan_sistem': totalPenjualanSistem,
        'selisih_kas': selisihKas,
        'status': DbConstants.shiftSelesai,
      },
      where: 'id = ?',
      whereArgs: [shiftId],
    );
  }

  Future<Shift?> getShiftAktif(int userId) async {
    final db = await _db;
    final maps = await db.query(
      _tableName,
      where: 'user_id = ? AND status = ?',
      whereArgs: [userId, DbConstants.shiftAktif],
      orderBy: 'waktu_mulai DESC',
      limit: 1,
    );
    return maps.isNotEmpty ? Shift.fromJson(maps.first) : null;
  }

  Future<Shift?> getShiftById(int id) async {
    final db = await _db;
    final maps = await db.query(_tableName, where: 'id = ?', whereArgs: [id]);
    return maps.isNotEmpty ? Shift.fromJson(maps.first) : null;
  }

  Future<List<Shift>> getShifts({
    int? userId,
    String? status,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final db = await _db;
    String? whereClause;
    List<dynamic>? whereArgs;

    if (userId != null || status != null || (startDate != null && endDate != null)) {
      List<String> conditions = [];
      whereArgs = [];

      if (userId != null) {
        conditions.add('user_id = ?');
        whereArgs.add(userId);
      }
      if (status != null) {
        conditions.add('status = ?');
        whereArgs.add(status);
      }
      if (startDate != null && endDate != null) {
        conditions.add('waktu_mulai BETWEEN ? AND ?');
        whereArgs.add(startDate.toIso8601String());
        whereArgs.add(endDate.toIso8601String());
      }

      whereClause = conditions.join(' AND ');
    }

    final maps = await db.query(
      _tableName,
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'waktu_mulai DESC',
    );

    return maps.map((map) => Shift.fromJson(map)).toList();
  }

  Future<Shift?> getLastClosedShiftByUserId(int userId) async {
    final db = await _db;
    final maps = await db.query(
      _tableName,
      where: 'user_id = ? AND status = ?',
      whereArgs: [userId, DbConstants.shiftSelesai],
      orderBy: 'waktu_selesai DESC',
      limit: 1,
    );
    return maps.isNotEmpty ? Shift.fromJson(maps.first) : null;
  }
}