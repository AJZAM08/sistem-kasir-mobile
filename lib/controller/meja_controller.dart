import 'package:get/get.dart';
import 'package:zoom_cashier/model/meja_model.dart';
import 'package:zoom_cashier/presentation/components/custom_snackbar.dart';
import 'package:zoom_cashier/services/meja_services.dart';

class MejaController extends GetxController {
  final MejaServices _mejaServices = MejaServices();

  final isLoading = false.obs;
  final allMeja = <Meja>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadAllMeja();
  }

  Future<void> loadAllMeja() async {
    try {
      isLoading.value = true;
      allMeja.value = await _mejaServices.getAllMeja();
    } catch (e) {
      AppSnackbar.error('Gagal memuat data meja');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateStatusMeja(int mejaId, StatusMeja newStatus) async {
    try {
      await _mejaServices.updateMejaStatus(mejaId, newStatus);
      await loadAllMeja();
      AppSnackbar.success('Status meja berhasil diperbarui');
    } catch (e) {
      AppSnackbar.error('Gagal memperbarui status meja');
    }
  }

  Future<Meja?> getMejaById(int id) async {
    try {
      return await _mejaServices.getMejaById(id);
    } catch (e) {
      AppSnackbar.error('Meja tidak ditemukan');
      return null;
    }
  }
}