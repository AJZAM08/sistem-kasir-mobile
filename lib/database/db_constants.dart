// Constants untuk menghindari magic strings
class DbConstants {
  // Status Meja
  static const String statusKosong = 'kosong';
  static const String statusSedangMain = 'sedang_main';
  static const String statusBillingsiap = 'billing_siap';

  // Metode Bayar
  static const String metodeTunai = 'tunai';
  static const String metodeQris = 'qris';

  // Status Shift
  static const String shiftAktif = 'aktif';
  static const String shiftSelesai = 'selesai';

  // Kategori Produk
  static const String kategoriMakanan = 'makanan';
  static const String kategoriMinuman = 'minuman';

  // User Role
  static const String roleManager = 'manager';
  static const String roleKasir = 'kasir';
}