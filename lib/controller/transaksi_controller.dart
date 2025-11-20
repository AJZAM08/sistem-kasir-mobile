import 'package:get/get.dart';
import 'package:zoom_cashier/controller/auth_controller.dart';
import 'package:zoom_cashier/controller/shift_controller.dart';
import 'package:zoom_cashier/model/meja_model.dart';
import 'package:zoom_cashier/model/tarif_meja.dart';
import 'package:zoom_cashier/model/transaksi_model.dart';
import 'package:zoom_cashier/presentation/components/custom_snackbar.dart';
import 'package:zoom_cashier/services/meja_services.dart';
import 'package:zoom_cashier/services/tarif_services.dart';
import 'package:zoom_cashier/services/transaksi_services.dart';

class TransaksiController extends GetxController {
  final MejaServices _mejaServices = MejaServices();
  final TarifServices _tarifServices = TarifServices();
  final TransaksiServices _transaksiServices = TransaksiServices();

  final isLoading = false.obs;
  final allMeja = <Meja>[].obs;
  final mejaWithTarif = <Map<String, dynamic>>[].obs;
  final selectedMeja = Rxn<Meja>();
  final selectedTarif = Rxn<TarifMeja>();

  @override
  void onInit() {
    super.onInit();
    loadMejaWithTarif();
  }

  AuthController get _authController {
    if (!Get.isRegistered<AuthController>()) {
      throw Exception('AuthController not registered');
    }
    return Get.find<AuthController>();
  }

  ShiftController get _shiftController {
    if (!Get.isRegistered<ShiftController>()) {
      throw Exception('ShiftController not registered');
    }
    return Get.find<ShiftController>();
  }

  Future<void> loadMejaWithTarif() async {
    try {
      isLoading.value = true;
      final result = await _mejaServices.getMejaWithTarif();
      mejaWithTarif.value = result;
      allMeja.value = result.map((item) => Meja.fromJson(item)).toList();
    } catch (e) {
      AppSnackbar.error('Gagal memuat data meja: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> selectMeja(Meja meja) async {
    try {
      if (!meja.isAvailable) {
        AppSnackbar.warning('Meja ${meja.nomorMeja} sedang tidak tersedia');
        return;
      }

      selectedMeja.value = meja;
      selectedTarif.value = await _tarifServices.getTarifById(meja.tarifMeja);
    } catch (e) {
      AppSnackbar.error('Gagal memuat data tarif: $e');
    }
  }

  void clearSelection() {
    selectedMeja.value = null;
    selectedTarif.value = null;
  }

  Future<void> mulaiMain({required bool isPaket, double? durasi}) async {
    try {
      if (selectedMeja.value == null || selectedTarif.value == null) {
        throw Exception('Meja atau tarif tidak valid');
      }

      final userId = _authController.currentUser.value?.id;
      final shiftId = _shiftController.currentShift.value?.id;

      if (userId == null || shiftId == null) {
        throw Exception('User atau shift tidak ditemukan');
      }

      isLoading.value = true;

      double totalSewa = 0;
      if (isPaket) {
        if (durasi == null || durasi <= 0) {
          throw Exception('Durasi paket harus lebih dari 0');
        }
        totalSewa = selectedTarif.value!.hargaPerJam * durasi;
      }

      final transaksi = Transaksi(
        mejaId: selectedMeja.value!.id!,
        userId: userId,
        shiftId: shiftId,
        waktuMulai: DateTime.now(),
        totalSewa: totalSewa,
        diskon: 0,
        pajak: 0,
        grandTotal: totalSewa,
        metodeBayar: MetodeBayar.tunai,
        nominalBayar: 0,
        isPaket: isPaket, // ← SET flag paket
        durasiPaket: isPaket ? durasi : null, // ← SET durasi paket
      );

      await _transaksiServices.createTransaksi(transaksi);
      await _mejaServices.updateMejaStatus(selectedMeja.value!.id!, StatusMeja.sedangMain);

      AppSnackbar.success(
        'Meja ${selectedMeja.value!.nomorMeja} mulai dimainkan\n'
        'Mode: ${isPaket ? "Paket $durasi jam" : "Open"}',
      );

      await loadMejaWithTarif();
      clearSelection();
    } catch (e) {
      AppSnackbar.error('Gagal memulai permainan: $e');
    } finally {
      isLoading.value = false;
    }
  }

  TarifMeja? getTarifForMeja(Meja meja) {
    try {
      final mejaData = mejaWithTarif.firstWhereOrNull((item) => item['id'] == meja.id);
      if (mejaData == null) return null;

      return TarifMeja(
        id: mejaData['tarif_meja'] as int?,
        namaTarif: mejaData['nama_tarif'] as String,
        hargaPerJam: (mejaData['harga_per_jam'] as num).toDouble(),
        hargaPaket: mejaData['harga_paket'] != null
            ? (mejaData['harga_paket'] as num).toDouble()
            : null,
        minimumWaktu: mejaData['minimum_waktu'] != null
            ? (mejaData['minimum_waktu'] as num).toDouble()
            : null,
        berlakuMulai: '',
        berlakuSampai: '',
      );
    } catch (e) {
      return null;
    }
  }
}