import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String databasePath = await getDatabasesPath();
    String path = join(databasePath, 'zoom_cashier.db');

    return await openDatabase(
      path, 
      version: 1,
      onCreate: _onCreate,
    );
  }

  void _onCreate(Database db, int version) async {
    // Tabel User
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        password TEXT NOT NULL,
        name TEXT NOT NULL,
        role TEXT NOT NULL
      )
    ''');

    // Tabel Tarif
    await db.execute('''
      CREATE TABLE tarif_meja (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_tarif TEXT NOT NULL,
        harga_per_jam REAL NOT NULL,
        harga_paket REAL,
        minimum_waktu REAL,
        berlaku_mulai TEXT NOT NULL,
        berlaku_sampai TEXT NOT NULL
      )
    ''');

    // Tabel Meja
    await db.execute('''
      CREATE TABLE meja (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nomor_meja TEXT NOT NULL,
        tipe_meja TEXT NOT NULL,
        status TEXT NOT NULL,
        tarif_meja INTEGER NOT NULL,
        FOREIGN KEY (tarif_meja) REFERENCES tarif_meja (id)
      )
    ''');

    // Tabel Produk
    await db.execute('''
      CREATE TABLE produk (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_produk TEXT NOT NULL,
        harga REAL NOT NULL,
        kategori TEXT NOT NULL,
        stok INTEGER NOT NULL,
        batas_stok_minimum INTEGER NOT NULL,
        gambar_url TEXT
      )
    ''');

    // Tabel Transaksi
    await db.execute('''
      CREATE TABLE transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        meja_id INTEGER NOT NULL,
        user_id INTEGER NOT NULL,
        waktu_mulai TEXT NOT NULL,
        waktu_selesai TEXT,
        total_sewa REAL NOT NULL,
        diskon REAL NOT NULL,
        pajak REAL NOT NULL,
        grand_total REAL NOT NULL,
        metode_bayar TEXT NOT NULL,
        nominal_bayar REAL,
        shift_id INTEGER,
        is_paket INTEGER DEFAULT 0,
        durasi_paket REAL,
        FOREIGN KEY (meja_id) REFERENCES meja (id),
        FOREIGN KEY (user_id) REFERENCES users (id),
        FOREIGN KEY (shift_id) REFERENCES shift (id)
      )
    ''');

    // Tabel Detail Transaksi
    await db.execute('''
      CREATE TABLE detil_transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transaksi_id INTEGER NOT NULL,
        produk_id INTEGER NOT NULL,
        kuantitas INTEGER NOT NULL,
        harga_saat_transaksi REAL NOT NULL,
        subtotal REAL NOT NULL,
        FOREIGN KEY (transaksi_id) REFERENCES transaksi (id),
        FOREIGN KEY (produk_id) REFERENCES produk (id)
      )
    ''');

    // Tabel Shift
    await db.execute('''
      CREATE TABLE shift (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        jenis_shift TEXT NOT NULL,
        tanggal TEXT NOT NULL,
        waktu_mulai TEXT NOT NULL,
        waktu_selesai TEXT,
        saldo_awal REAL NOT NULL,
        saldo_akhir_fisik REAL,
        total_penjualan_sistem REAL,
        selisih_kas REAL,
        status TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    // Seed data sama seperti sebelumnya...
    await db.insert('users', {
      'username': 'manager1',
      'password': '12345',
      'name': 'Budi Manager',
      'role': 'manager',
    });

    await db.insert('users', {
      'username': 'kasir1',
      'password': '12345',
      'name': 'Siti Kasir',
      'role': 'kasir',
    });

    await db.insert('users', {
      'username': 'kasir2',
      'password': '12345',
      'name': 'Andi Kasir',
      'role': 'kasir',
    });

    await db.insert('tarif_meja', {
      'nama_tarif': 'Tarif Weekday',
      'harga_per_jam': 25000.0,
      'harga_paket': 75000.0,
      'minimum_waktu': 1.0,
      'berlaku_mulai': '2024-01-01T00:00:00',
      'berlaku_sampai': '2025-12-31T23:59:59',
    });

    await db.insert('tarif_meja', {
      'nama_tarif': 'Tarif Weekend',
      'harga_per_jam': 35000.0,
      'harga_paket': 100000.0,
      'minimum_waktu': 1.0,
      'berlaku_mulai': '2024-01-01T00:00:00',
      'berlaku_sampai': '2025-12-31T23:59:59',
    });

    await db.insert('tarif_meja', {
      'nama_tarif': 'Tarif VIP',
      'harga_per_jam': 50000.0,
      'harga_paket': 150000.0,
      'minimum_waktu': 2.0,
      'berlaku_mulai': '2024-01-01T00:00:00',
      'berlaku_sampai': '2025-12-31T23:59:59',
    });

    for (int i = 1; i <= 6; i++) {
      await db.insert('meja', {
        'nomor_meja': 'M${i.toString().padLeft(2, '0')}',
        'tipe_meja': 'kecil',
        'status': 'kosong',
        'tarif_meja': 1,
      });
    }

    for (int i = 7; i <= 10; i++) {
      await db.insert('meja', {
        'nomor_meja': 'M${i.toString().padLeft(2, '0')}',
        'tipe_meja': 'besar',
        'status': 'kosong',
        'tarif_meja': 2,
      });
    }

    for (int i = 11; i <= 12; i++) {
      await db.insert('meja', {
        'nomor_meja': 'VIP${i - 10}',
        'tipe_meja': 'besar',
        'status': 'kosong',
        'tarif_meja': 3,
      });
    }

    await db.insert('produk', {
      'nama_produk': 'Nasi Goreng',
      'harga': 20000.0,
      'kategori': 'makanan',
      'stok': 50,
      'batas_stok_minimum': 10,
      'gambar_url': 'https://images.unsplash.com/photo-1603133872878-684f208fb84b?w=400',
    });

    await db.insert('produk', {
      'nama_produk': 'Mie Goreng',
      'harga': 18000.0,
      'kategori': 'makanan',
      'stok': 45,
      'batas_stok_minimum': 10,
      'gambar_url': 'https://images.unsplash.com/photo-1585032226651-759b368d7246?w=400',
    });

    await db.insert('produk', {
      'nama_produk': 'French Fries',
      'harga': 15000.0,
      'kategori': 'makanan',
      'stok': 60,
      'batas_stok_minimum': 15,
      'gambar_url': 'https://images.unsplash.com/photo-1576107232684-1279f390859f?w=400',
    });

    await db.insert('produk', {
      'nama_produk': 'Chicken Wings',
      'harga': 25000.0,
      'kategori': 'makanan',
      'stok': 40,
      'batas_stok_minimum': 10,
      'gambar_url': 'https://images.unsplash.com/photo-1527477396000-e27163b481c2?w=400',
    });

    await db.insert('produk', {
      'nama_produk': 'Pizza Slice',
      'harga': 22000.0,
      'kategori': 'makanan',
      'stok': 30,
      'batas_stok_minimum': 8,
      'gambar_url': 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=400',
    });

    await db.insert('produk', {
      'nama_produk': 'Es Teh',
      'harga': 5000.0,
      'kategori': 'minuman',
      'stok': 100,
      'batas_stok_minimum': 20,
      'gambar_url': 'https://images.unsplash.com/photo-1556679343-c7306c1976bc?w=400',
    });

    await db.insert('produk', {
      'nama_produk': 'Es Jeruk',
      'harga': 7000.0,
      'kategori': 'minuman',
      'stok': 80,
      'batas_stok_minimum': 20,
      'gambar_url': 'https://images.unsplash.com/photo-1600271886742-f049cd451bba?w=400',
    });

    await db.insert('produk', {
      'nama_produk': 'Kopi',
      'harga': 10000.0,
      'kategori': 'minuman',
      'stok': 70,
      'batas_stok_minimum': 15,
      'gambar_url': 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=400',
    });

    await db.insert('produk', {
      'nama_produk': 'Coca Cola',
      'harga': 8000.0,
      'kategori': 'minuman',
      'stok': 90,
      'batas_stok_minimum': 20,
      'gambar_url': 'https://images.unsplash.com/photo-1554866585-cd94860890b7?w=400',
    });

    await db.insert('produk', {
      'nama_produk': 'Mineral Water',
      'harga': 5000.0,
      'kategori': 'minuman',
      'stok': 120,
      'batas_stok_minimum': 30,
      'gambar_url': 'https://images.unsplash.com/photo-1548839140-29a749e1cf4d?w=400',
    });

    await db.insert('produk', {
      'nama_produk': 'Milkshake',
      'harga': 15000.0,
      'kategori': 'minuman',
      'stok': 50,
      'batas_stok_minimum': 10,
      'gambar_url': 'https://images.unsplash.com/photo-1572490122747-3968b75cc699?w=400',
    });

    await db.insert('produk', {
      'nama_produk': 'Smoothie',
      'harga': 18000.0,
      'kategori': 'minuman',
      'stok': 40,
      'batas_stok_minimum': 8,
      'gambar_url': 'https://images.unsplash.com/photo-1505252585461-04db1eb84625?w=400',
    });
  }
}