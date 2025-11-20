import 'package:sqflite/sqflite.dart';
import 'package:zoom_cashier/database/db_helper.dart';
import 'package:zoom_cashier/database/db_constants.dart';
import 'package:zoom_cashier/model/produk_model.dart';

class ProdukServices {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final String _tableName = 'produk';

  Future<Database> get _db async => await _databaseHelper.database;

  Future<int> createProduk(Produk produk) async {
    final db = await _db;
    return await db.insert(_tableName, produk.toJson());
  }

  Future<List<Produk>> getAllProduk() async {
    final db = await _db;
    final maps = await db.query(_tableName);
    return maps.map((map) => Produk.fromJson(map)).toList();
  }

  Future<Produk?> getProdukById(int id) async {
    final db = await _db;
    final maps = await db.query(_tableName, where: 'id = ?', whereArgs: [id]);
    return maps.isNotEmpty ? Produk.fromJson(maps.first) : null;
  }

  Future<List<Produk>> getProdukByKategori(KategoriProduk kategori) async {
    final db = await _db;
    final kategoriString = kategori == KategoriProduk.makanan 
        ? DbConstants.kategoriMakanan 
        : DbConstants.kategoriMinuman;
    final maps = await db.query(_tableName, where: 'kategori = ?', whereArgs: [kategoriString]);
    return maps.map((map) => Produk.fromJson(map)).toList();
  }

  Future<int> updateProduk(Produk produk) async {
    final db = await _db;
    return await db.update(_tableName, produk.toJson(), where: 'id = ?', whereArgs: [produk.id]);
  }

  Future<int> deleteProduk(int id) async {
    final db = await _db;
    return await db.delete(_tableName, where: 'id = ?', whereArgs: [id]);
  }

  // Atomic update untuk menghindari race condition
  Future<int> kurangiStok(int produkId, int jumlah) async {
    if (jumlah <= 0) {
      throw Exception('Jumlah harus lebih dari 0');
    }

    final db = await _db;
    return await db.transaction((txn) async {
      final maps = await txn.query(_tableName, where: 'id = ?', whereArgs: [produkId]);
      
      if (maps.isEmpty) {
        throw Exception('Produk tidak ditemukan');
      }

      final produk = Produk.fromJson(maps.first);
      final stokBaru = produk.stok - jumlah;
      
      if (stokBaru < 0) {
        throw Exception('Stok tidak mencukupi');
      }

      return await txn.update(
        _tableName,
        {'stok': stokBaru},
        where: 'id = ?',
        whereArgs: [produkId],
      );
    });
  }

  Future<int> tambahStok(int produkId, int jumlah) async {
    if (jumlah <= 0) {
      throw Exception('Jumlah harus lebih dari 0');
    }

    final db = await _db;
    return await db.transaction((txn) async {
      final maps = await txn.query(_tableName, where: 'id = ?', whereArgs: [produkId]);
      
      if (maps.isEmpty) {
        throw Exception('Produk tidak ditemukan');
      }

      final produk = Produk.fromJson(maps.first);
      final stokBaru = produk.stok + jumlah;

      return await txn.update(
        _tableName,
        {'stok': stokBaru},
        where: 'id = ?',
        whereArgs: [produkId],
      );
    });
  }

  Future<List<Produk>> getProdukStokRendah() async {
    final db = await _db;
    final maps = await db.rawQuery(
      'SELECT * FROM $_tableName WHERE stok <= batas_stok_minimum ORDER BY stok ASC',
    );
    return maps.map((map) => Produk.fromJson(map)).toList();
  }

  Future<bool> cekStokTersedia(int produkId, int jumlahDiminta) async {
    final produk = await getProdukById(produkId);
    return produk != null && produk.stok >= jumlahDiminta;
  }

  Future<List<Produk>> searchProdukByName(String keyword) async {
    final db = await _db;
    final maps = await db.query(_tableName, where: 'nama_produk LIKE ?', whereArgs: ['%$keyword%']);
    return maps.map((map) => Produk.fromJson(map)).toList();
  }
}