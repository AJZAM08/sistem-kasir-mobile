import 'package:get/get.dart';
import 'package:zoom_cashier/controller/auth_controller.dart';
import 'package:zoom_cashier/database/db_constants.dart';
import 'package:zoom_cashier/model/shift_model.dart';
import 'package:zoom_cashier/presentation/components/custom_snackbar.dart';
import 'package:zoom_cashier/services/shift_services.dart';
import 'package:zoom_cashier/services/transaksi_services.dart';

class ShiftController extends GetxController {
  final ShiftServices _shiftServices = ShiftServices();
  final TransaksiServices _transaksiServices = TransaksiServices();

  final isLoading = false.obs;
  final currentShift = Rxn<Shift>();

  @override
  void onInit() {
    super.onInit();
    checkShiftAktif();
  }

  AuthController get _authController {
    if (!Get.isRegistered<AuthController>()) {
      throw Exception('AuthController not registered');
    }
    return Get.find<AuthController>();
  }

  int? get _userId => _authController.currentUser.value?.id;

  Future<void> checkShiftAktif() async {
    try {
      if (_userId == null) return;
      currentShift.value = await _shiftServices.getShiftAktif(_userId!);
    } catch (e) {
      AppSnackbar.error('Gagal memeriksa shift aktif: $e');
    }
  }

  Future<void> bukaShift(double saldoAwal, JenisShift jenis) async {
    try {
      if (_userId == null) {
        AppSnackbar.error('User tidak ditemukan. Silakan login kembali.');
        return;
      }

      await checkShiftAktif();
      if (currentShift.value != null) {
        AppSnackbar.warning('Anda sudah memiliki shift aktif!');
        return;
      }

      isLoading.value = true;

      await _shiftServices.bukaShift(_userId!, saldoAwal, jenis);
      await checkShiftAktif();

      AppSnackbar.success('Shift berhasil dibuka');
      Get.offAllNamed('/kasirDashboard');
    } catch (e) {
      AppSnackbar.error('Gagal membuka shift: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> tutupShift(double saldoAkhirFisik) async {
    try {
      if (currentShift.value == null) {
        AppSnackbar.warning('Tidak ada shift aktif untuk ditutup');
        return;
      }

      isLoading.value = true;

      final shiftId = currentShift.value!.id!;
      final totalPenjualanSistem = await _transaksiServices.getTotalPenjualan(
        shiftId: shiftId,
      );

      await _shiftServices.tutupShift(shiftId, saldoAkhirFisik, totalPenjualanSistem);

      final selisih = saldoAkhirFisik - totalPenjualanSistem;
      currentShift.value = null;

      AppSnackbar.success('Shift berhasil ditutup. Selisih: Rp ${selisih.toStringAsFixed(0)}');
      Get.offAllNamed('/login');
    } catch (e) {
      AppSnackbar.error('Gagal menutup shift: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> checkActiveTransactions() async {
    if (currentShift.value == null) return false;
    return await _transaksiServices.hasActiveTransactions(currentShift.value!.id!);
  }

  Future<void> autoCloseShift() async {
    try {
      if (currentShift.value == null) {
        throw Exception('Tidak ada shift aktif');
      }

      isLoading.value = true;

      final shiftId = currentShift.value!.id!;
      final saldoAwal = currentShift.value!.saldoAwal;

      final totalTunai = await _transaksiServices.getTotalPenjualan(
        shiftId: shiftId,
        metodeBayar: DbConstants.metodeTunai,
      );

      final totalNonTunai = await _transaksiServices.getTotalPenjualan(
        shiftId: shiftId,
        metodeBayar: DbConstants.metodeQris,
      );

      final totalCompliment = await _transaksiServices.getTotalCompliment(shiftId);

      final saldoAkhirFisik = saldoAwal + totalTunai;
      final totalPenjualanSistem = totalTunai + totalNonTunai;

      await _shiftServices.tutupShift(shiftId, saldoAkhirFisik, totalPenjualanSistem);

      currentShift.value = null;

      AppSnackbar.success(
        'Saldo Akhir: Rp ${saldoAkhirFisik.toStringAsFixed(0)}\n'
        'Tunai: Rp ${totalTunai.toStringAsFixed(0)}\n'
        'QRIS: Rp ${totalNonTunai.toStringAsFixed(0)}\n'
        'Compliment: Rp ${totalCompliment.toStringAsFixed(0)}',
        title: 'Shift Ditutup',
      );
    } catch (e) {
      AppSnackbar.error('Gagal menutup shift: $e');
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  Future<Shift?> getLastClosedShift(int userId) async {
    return await _shiftServices.getLastClosedShiftByUserId(userId);
  }
}