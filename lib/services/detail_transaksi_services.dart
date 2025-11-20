import 'package:sqflite/sqflite.dart';
import 'package:zoom_cashier/database/db_helper.dart';
import 'package:zoom_cashier/model/detail_transaksi_model.dart';

class DetailTransaksiServices {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final String _tableName = 'detil_transaksi';

  Future<Database> get _db async => await _databaseHelper.database;

  Future<int> createDetailTransaksi(DetilTransaksi detilTransaksi) async {
    final db = await _db;
    return await db.insert(_tableName, detilTransaksi.toJson());
  }

  Future<List<DetilTransaksi>> getDetailsByTransaksiId(int transaksiId) async {
    final db = await _db;
    final maps = await db.query(_tableName, where: 'transaksi_id = ?', whereArgs: [transaksiId]);
    return maps.map((map) => DetilTransaksi.fromJson(map)).toList();
  }

  Future<DetilTransaksi?> getDetailTransaksiById(int id) async {
    final db = await _db;
    final maps = await db.query(_tableName, where: 'id = ?', whereArgs: [id]);
    return maps.isNotEmpty ? DetilTransaksi.fromJson(maps.first) : null;
  }

  Future<int> updateKuantitas(int detailId, int kuantitasBaru) async {
    if (kuantitasBaru <= 0) {
      throw Exception('Kuantitas harus lebih dari 0');
    }

    final db = await _db;
    final detail = await getDetailTransaksiById(detailId);
    if (detail == null) {
      throw Exception('Detail transaksi tidak ditemukan');
    }

    final subtotalBaru = detail.hargaSaatTransaksi * kuantitasBaru;

    return await db.update(
      _tableName,
      {'kuantitas': kuantitasBaru, 'subtotal': subtotalBaru},
      where: 'id = ?',
      whereArgs: [detailId],
    );
  }

  Future<int> deleteDetailTransaksi(int id) async {
    final db = await _db;
    return await db.delete(_tableName, where: 'id = ?', whereArgs: [id]);
  }

  Future<double> getTotalFnBByTransaksiId(int transaksiId) async {
    final db = await _db;
    final result = await db.rawQuery(
      'SELECT SUM(subtotal) as total FROM $_tableName WHERE transaksi_id = ?',
      [transaksiId],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<List<Map<String, dynamic>>> getDetailsWithProdukByTransaksiId(int transaksiId) async {
    final db = await _db;
    return await db.rawQuery('''
      SELECT 
        dt.*,
        p.nama_produk,
        p.kategori,
        p.gambar_url
      FROM detil_transaksi dt
      JOIN produk p ON dt.produk_id = p.id
      WHERE dt.transaksi_id = ?
    ''', [transaksiId]);
  }

  Future<DetilTransaksi?> getDetailByTransaksiAndProduk(int transaksiId, int produkId) async {
    final db = await _db;
    final maps = await db.query(
      _tableName,
      where: 'transaksi_id = ? AND produk_id = ?',
      whereArgs: [transaksiId, produkId],
      limit: 1,
    );
    return maps.isNotEmpty ? DetilTransaksi.fromJson(maps.first) : null;
  }

  Future<List<Map<String, dynamic>>> getProdukTerlaris({
    DateTime? startDate,
    DateTime? endDate,
    int? limit,
  }) async {
    final db = await _db;
    
    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (startDate != null && endDate != null) {
      whereClause = 'WHERE t.waktu_mulai BETWEEN ? AND ?';
      whereArgs = [startDate.toIso8601String(), endDate.toIso8601String()];
    }

    return await db.rawQuery('''
      SELECT 
        p.id,
        p.nama_produk,
        p.kategori,
        SUM(dt.kuantitas) as total_terjual,
        SUM(dt.subtotal) as total_pendapatan
      FROM detil_transaksi dt
      JOIN produk p ON dt.produk_id = p.id
      JOIN transaksi t ON dt.transaksi_id = t.id
      $whereClause
      GROUP BY dt.produk_id
      ORDER BY total_terjual DESC
      ${limit != null ? 'LIMIT $limit' : ''}
    ''', whereArgs);
  }
}