import 'package:get/get.dart';
import 'package:zoom_cashier/controller/shift_controller.dart';
import 'package:zoom_cashier/model/user_model.dart';
import 'package:zoom_cashier/presentation/components/custom_snackbar.dart';
import 'package:zoom_cashier/services/user_services.dart';

class AuthController extends GetxController {
  final UserServices _userServices = UserServices();

  final isLoading = false.obs;
  final currentUser = Rxn<User>();
  final isLoggedIn = false.obs;

  Future<void> login(String username, String password) async {
    try {
      isLoading.value = true;
      final user = await _userServices.login(username, password);

      if (user != null) {
        currentUser.value = user;
        isLoggedIn.value = true;

        AppSnackbar.success('Selamat Datang, ${user.name}', title: 'Berhasil Login');

        if (user.role == UserRole.kasir) {
          Get.offAllNamed('/shiftPage');
        } else {
          Get.offAllNamed('/managerDashboard');
        }
      } else {
        AppSnackbar.error('Username atau Password salah', title: 'Gagal Login');
      }
    } catch (e) {
      AppSnackbar.error('Terjadi Error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void logout() {
    currentUser.value = null;
    isLoggedIn.value = false;
    Get.offAllNamed('/login');
  }

  Future<void> logoutWithShiftClose() async {
    try {
      if (Get.isRegistered<ShiftController>()) {
        final shiftController = Get.find<ShiftController>();

        if (shiftController.currentShift.value != null) {
          final hasActiveTransaction = await shiftController.checkActiveTransactions();

          if (hasActiveTransaction) {
            AppSnackbar.warning(
              'Masih ada meja yang sedang bermain. Selesaikan transaksi terlebih dahulu.',
            );
            return;
          }

          await shiftController.autoCloseShift();
          await Future.delayed(const Duration(seconds: 2));
        }
      }

      logout();
    } catch (e) {
      Get.defaultDialog(
        title: 'Error',
        middleText: 'Terjadi kesalahan saat menutup shift. Tetap logout?',
        textConfirm: 'Ya, Logout',
        textCancel: 'Batal',
        onConfirm: () {
          Get.back();
          logout();
        },
      );
    }
  }

  bool get isUserLoggedIn => currentUser.value != null;
}