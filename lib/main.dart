import 'package:flutter/material.dart';
import 'package:zoom_cashier/controller/auth_controller.dart';
import 'package:zoom_cashier/controller/detail_transaksi_controller.dart';
import 'package:zoom_cashier/controller/meja_controller.dart';
import 'package:zoom_cashier/controller/produk_controller.dart';
import 'package:zoom_cashier/controller/shift_controller.dart';
import 'package:zoom_cashier/controller/tarif_controller.dart';
import 'package:zoom_cashier/controller/transaksi_controller.dart';
import 'package:zoom_cashier/database/db_helper.dart';
import 'package:get/get.dart';
import 'package:zoom_cashier/presentation/auth/login_page.dart';
import 'package:zoom_cashier/presentation/dashboard.dart';
import 'package:zoom_cashier/presentation/shift_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dbHelper = DatabaseHelper();
  await dbHelper.database;

  // Initialize GetX controllers
  Get.put(AuthController(), permanent: true);
  Get.put(MejaController(), permanent: true);
  Get.put(ShiftController(), permanent: true);
  Get.put(TransaksiController(), permanent: true);
  Get.put(DetailTransaksiController(), permanent: true);
  Get.put(ProdukController(), permanent: true);
  Get.put(TarifController(), permanent: true);
  runApp(MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: const ColorScheme.dark(primary: Colors.blueAccent),
      ),
      debugShowCheckedModeBanner: false,
      title: 'Zoom Cashier',
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginPage(),
        '/kasirDashboard': (context) => const DashboardKasir(),
        '/managerDashboard': (context) => const DashboardManager(),
        '/shiftPage': (context) => const ShiftPage(),
      },
    );
  }
}
