import 'package:sqflite/sqflite.dart';
import 'package:zoom_cashier/database/db_helper.dart';
import 'package:zoom_cashier/database/db_constants.dart';
import 'package:zoom_cashier/model/meja_model.dart';

class MejaServices {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final String _tableName = 'meja';

  Future<Database> get _db async => await _databaseHelper.database;

  Future<int> createMeja(Meja meja) async {
    final db = await _db;
    return await db.insert(_tableName, meja.toJson());
  }

  Future<List<Meja>> getAllMeja() async {
    final db = await _db;
    final maps = await db.query(_tableName);
    return maps.map((map) => Meja.fromJson(map)).toList();
  }

  Future<Meja?> getMejaById(int id) async {
    final db = await _db;
    final maps = await db.query(_tableName, where: 'id = ?', whereArgs: [id]);
    return maps.isNotEmpty ? Meja.fromJson(maps.first) : null;
  }

  Future<int> updateMeja(Meja meja) async {
    final db = await _db;
    return await db.update(_tableName, meja.toJson(), where: 'id = ?', whereArgs: [meja.id]);
  }

  Future<int> deleteMeja(int id) async {
    final db = await _db;
    return await db.delete(_tableName, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateMejaStatus(int mejaId, StatusMeja newStatus) async {
    final db = await _db;
    final statusString = newStatus == StatusMeja.kosong
        ? DbConstants.statusKosong
        : newStatus == StatusMeja.sedangMain
            ? DbConstants.statusSedangMain
            : DbConstants.statusBillingsiap;

    return await db.update(
      _tableName,
      {'status': statusString},
      where: 'id = ?',
      whereArgs: [mejaId],
    );
  }

  Future<List<Meja>> getMejaByStatus(StatusMeja status) async {
    final db = await _db;
    final statusString = status == StatusMeja.kosong
        ? DbConstants.statusKosong
        : status == StatusMeja.sedangMain
            ? DbConstants.statusSedangMain
            : DbConstants.statusBillingsiap;

    final maps = await db.query(_tableName, where: 'status = ?', whereArgs: [statusString]);
    return maps.map((map) => Meja.fromJson(map)).toList();
  }

  Future<List<Meja>> getMejaKosong() async {
    return await getMejaByStatus(StatusMeja.kosong);
  }

  Future<List<Map<String, dynamic>>> getMejaWithTarif() async {
    final db = await _db;
    return await db.rawQuery('''
      SELECT 
        m.*, 
        t.nama_tarif, 
        t.harga_per_jam,
        t.harga_paket,
        t.minimum_waktu
      FROM meja m
      JOIN tarif_meja t ON m.tarif_meja = t.id
    ''');
  }

  Future<Map<String, dynamic>?> getMejaWithTarifById(int mejaId) async {
    final db = await _db;
    final result = await db.rawQuery('''
      SELECT 
        m.*, 
        t.nama_tarif, 
        t.harga_per_jam,
        t.harga_paket,
        t.minimum_waktu
      FROM meja m
      JOIN tarif_meja t ON m.tarif_meja = t.id
      WHERE m.id = ?
    ''', [mejaId]);
    
    return result.isNotEmpty ? result.first : null;
  }

  Future<List<Meja>> searchMejaByNomor(String keyword) async {
    final db = await _db;
    final maps = await db.query(_tableName, where: 'nomor_meja LIKE ?', whereArgs: ['%$keyword%']);
    return maps.map((map) => Meja.fromJson(map)).toList();
  }
}