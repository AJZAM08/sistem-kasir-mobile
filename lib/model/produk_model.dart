class Produk {
  final int? id;
  final String namaProduk;
  final double harga;
  final KategoriProduk kategori;
  final int stok;
  final int batasStokMinimum;
  final String? gambarUrl;

  Produk({
    this.id,
    required this.namaProduk,
    required this.harga,
    required this.kategori,
    required this.stok,
    required this.batasStokMinimum,
    this.gambarUrl,
  });

  factory Produk.fromJson(Map<String, dynamic> json) => Produk(
    id: json['id'] as int?,
    namaProduk: json['nama_produk'] as String,
    harga: (json['harga'] as num).toDouble(),
    kategori: json['kategori'] == 'makanan' ? KategoriProduk.makanan : KategoriProduk.minuman,
    stok: json['stok'] as int,
    batasStokMinimum: json['batas_stok_minimum'] as int,
    gambarUrl: json['gambar_url'] as String?,
  );

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_produk': namaProduk,
      'harga': harga,
      'kategori': kategori == KategoriProduk.makanan ? 'makanan' : 'minuman',
      'stok': stok,
      'batas_stok_minimum': batasStokMinimum,
      'gambar_url': gambarUrl,
    };
  }

  //HELPER
  bool get isAvailable => stok > 0;

  String get kategoriString {
    switch (kategori) {
      case KategoriProduk.makanan:
        return 'Makanan';
      case KategoriProduk.minuman:
        return 'Minuman';
    }
  }

  String get formattedHarga {
    return 'Rp ${harga.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }
}

enum KategoriProduk { makanan, minuman }
