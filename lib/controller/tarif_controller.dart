import 'package:get/get.dart';
import 'package:zoom_cashier/model/tarif_meja.dart';
import 'package:zoom_cashier/presentation/components/custom_snackbar.dart';
import 'package:zoom_cashier/services/tarif_services.dart';

class TarifController extends GetxController {
  final TarifServices _tarifServices = TarifServices();

  final isLoading = false.obs;
  final allTarif = <TarifMeja>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadAllTarif();
  }

  Future<void> loadAllTarif() async {
    try {
      isLoading.value = true;
      allTarif.value = await _tarifServices.getAllTarif();
    } catch (e) {
      AppSnackbar.error('Gagal memuat data tarif');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createTarif(TarifMeja tarif) async {
    try {
      await _tarifServices.createTarif(tarif);
      await loadAllTarif();
      AppSnackbar.success('Tarif berhasil ditambahkan');
    } catch (e) {
      AppSnackbar.error('Gagal menambahkan tarif');
    }
  }

  Future<void> updateTarif(TarifMeja tarif) async {
    try {
      await _tarifServices.updateTarif(tarif);
      await loadAllTarif();
      AppSnackbar.success('Tarif berhasil diupdate');
    } catch (e) {
      AppSnackbar.error('Gagal mengupdate tarif');
    }
  }

  Future<void> deleteTarif(int id) async {
    try {
      await _tarifServices.deleteTarif(id);
      await loadAllTarif();
      AppSnackbar.success('Tarif berhasil dihapus');
    } catch (e) {
      AppSnackbar.error('Gagal menghapus tarif');
    }
  }
}