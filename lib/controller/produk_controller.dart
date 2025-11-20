import 'package:get/get.dart';
import 'package:zoom_cashier/model/produk_model.dart';
import 'package:zoom_cashier/presentation/components/custom_snackbar.dart';
import 'package:zoom_cashier/services/produk_services.dart';

class ProdukController extends GetxController {
  final ProdukServices _produkServices = ProdukServices();

  final isLoading = false.obs;
  final allProduk = <Produk>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadAllProduk();
  }

  Future<void> loadAllProduk() async {
    try {
      isLoading.value = true;
      allProduk.value = await _produkServices.getAllProduk();
    } catch (e) {
      AppSnackbar.error('Gagal memuat data produk');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createProduk(Produk produk) async {
    try {
      await _produkServices.createProduk(produk);
      await loadAllProduk();
      AppSnackbar.success('Produk berhasil ditambahkan');
    } catch (e) {
      AppSnackbar.error('Gagal menambahkan produk');
    }
  }

  Future<void> updateProduk(Produk produk) async {
    try {
      await _produkServices.updateProduk(produk);
      await loadAllProduk();
      AppSnackbar.success('Produk berhasil diupdate');
    } catch (e) {
      AppSnackbar.error('Gagal mengupdate produk');
    }
  }

  Future<void> deleteProduk(int id) async {
    try {
      await _produkServices.deleteProduk(id);
      await loadAllProduk();
      AppSnackbar.success('Produk berhasil dihapus');
    } catch (e) {
      AppSnackbar.error('Gagal menghapus produk');
    }
  }
}