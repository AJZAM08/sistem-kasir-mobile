import 'package:sqflite/sqflite.dart';
import 'package:zoom_cashier/database/db_helper.dart';
import 'package:zoom_cashier/database/db_constants.dart';
import 'package:zoom_cashier/model/user_model.dart';

class UserServices {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final String _tableName = 'users';

  Future<Database> get _db async => await _databaseHelper.database;

  Future<User?> login(String username, String password) async {
    final db = await _db;
    final maps = await db.query(
      _tableName,
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    return maps.isNotEmpty ? User.fromJson(maps.first) : null;
  }

  Future<int> createUser(User user) async {
    final db = await _db;
    return await db.insert(_tableName, user.toJson());
  }

  Future<List<User>> getAllUsers() async {
    final db = await _db;
    final maps = await db.query(_tableName);
    return maps.map((map) => User.fromJson(map)).toList();
  }

  Future<User?> getUserById(int id) async {
    final db = await _db;
    final maps = await db.query(_tableName, where: 'id = ?', whereArgs: [id]);
    return maps.isNotEmpty ? User.fromJson(maps.first) : null;
  }

  Future<User?> getUserByUsername(String username) async {
    final db = await _db;
    final maps = await db.query(_tableName, where: 'username = ?', whereArgs: [username]);
    return maps.isNotEmpty ? User.fromJson(maps.first) : null;
  }

  Future<int> updateUser(User user) async {
    final db = await _db;
    return await db.update(_tableName, user.toJson(), where: 'id = ?', whereArgs: [user.id]);
  }

  Future<int> deleteUser(int id) async {
    final db = await _db;
    return await db.delete(_tableName, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<User>> getUsersByRole(UserRole role) async {
    final db = await _db;
    final roleString = role == UserRole.manager ? DbConstants.roleManager : DbConstants.roleKasir;
    final maps = await db.query(_tableName, where: 'role = ?', whereArgs: [roleString]);
    return maps.map((map) => User.fromJson(map)).toList();
  }
}