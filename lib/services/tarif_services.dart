import 'package:sqflite/sqflite.dart';
import 'package:zoom_cashier/database/db_helper.dart';
import 'package:zoom_cashier/model/tarif_meja.dart';

class TarifServices {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final String _tableName = 'tarif_meja';

  Future<Database> get _db async => await _databaseHelper.database;

  Future<int> createTarif(TarifMeja tarif) async {
    final db = await _db;
    return await db.insert(_tableName, tarif.toJson());
  }

  Future<List<TarifMeja>> getAllTarif() async {
    final db = await _db;
    final maps = await db.query(_tableName);
    return maps.map((map) => TarifMeja.fromJson(map)).toList();
  }

  Future<TarifMeja?> getTarifById(int id) async {
    final db = await _db;
    final maps = await db.query(_tableName, where: 'id = ?', whereArgs: [id]);
    return maps.isNotEmpty ? TarifMeja.fromJson(maps.first) : null;
  }

  Future<int> updateTarif(TarifMeja tarif) async {
    final db = await _db;
    return await db.update(_tableName, tarif.toJson(), where: 'id = ?', whereArgs: [tarif.id]);
  }

  Future<int> deleteTarif(int id) async {
    final db = await _db;
    return await db.delete(_tableName, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<TarifMeja>> getTarifAktif() async {
    final db = await _db;
    final now = DateTime.now().toIso8601String();
    final maps = await db.query(
      _tableName,
      where: 'berlaku_mulai <= ? AND berlaku_sampai >= ?',
      whereArgs: [now, now],
    );
    return maps.map((map) => TarifMeja.fromJson(map)).toList();
  }

  Future<List<TarifMeja>> searchTarifByName(String keyword) async {
    final db = await _db;
    final maps = await db.query(_tableName, where: 'nama_tarif LIKE ?', whereArgs: ['%$keyword%']);
    return maps.map((map) => TarifMeja.fromJson(map)).toList();
  }
}