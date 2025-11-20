import 'dart:async';
import 'package:get/get.dart';
import 'package:zoom_cashier/controller/shift_controller.dart';
import 'package:zoom_cashier/model/meja_model.dart';
import 'package:zoom_cashier/model/produk_model.dart';
import 'package:zoom_cashier/model/transaksi_model.dart';
import 'package:zoom_cashier/model/detail_transaksi_model.dart';
import 'package:zoom_cashier/services/meja_services.dart';
import 'package:zoom_cashier/services/produk_services.dart';
import 'package:zoom_cashier/services/transaksi_services.dart';
import 'package:zoom_cashier/services/detail_transaksi_services.dart';
import 'package:zoom_cashier/utils/billing_utils.dart';

import '../presentation/components/custom_snackbar.dart';

class DetailTransaksiController extends GetxController {
  final MejaServices _mejaServices = MejaServices();
  final TransaksiServices _transaksiServices = TransaksiServices();
  final DetailTransaksiServices _detailServices = DetailTransaksiServices();
  final ProdukServices _produkServices = ProdukServices();

  final isLoading = false.obs;
  final activeTransactions = <Map<String, dynamic>>[].obs;
  final billingReadyTransactions = <Map<String, dynamic>>[].obs;
  final selectedTransaction = Rxn<Map<String, dynamic>>();
  final detailItems = <Map<String, dynamic>>[].obs;
  final allProduk = <Produk>[].obs;
  final diskon = 0.0.obs;
  final pajakPercent = 10.0;
  final selectedProduk = Rxn<Produk>();

  Timer? _refreshTimer;

  @override
  void onInit() {
    super.onInit();
    loadAllTransactions();
    loadAllProduk();
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => loadAllTransactions(),
    );
  }

  @override
  void onClose() {
    _refreshTimer?.cancel();
    super.onClose();
  }

  ShiftController get _shiftController {
    if (!Get.isRegistered<ShiftController>()) {
      throw Exception('ShiftController not registered');
    }
    return Get.find<ShiftController>();
  }

  Future<void> loadAllTransactions() async {
    try {
      final currentShiftId = _shiftController.currentShift.value?.id;
      if (currentShiftId == null) return;

      final allTrx = await _transaksiServices.getTransaksi(
        shiftId: currentShiftId,
      );

      List<Map<String, dynamic>> active = [];
      List<Map<String, dynamic>> billingReady = [];

      for (var trx in allTrx) {
        final meja = await _mejaServices.getMejaById(trx.mejaId);
        if (meja == null) continue;

        final trxData = {'transaksi': trx, 'meja': meja};

        if (trx.waktuSelesai == null) {
          active.add(trxData);
        } else if (!trx.isPaid) {
          billingReady.add(trxData);
        }
      }

      activeTransactions.value = active;
      billingReadyTransactions.value = billingReady;
    } catch (e) {
      // Silent fail untuk auto refresh
    }
  }

  Future<void> loadAllProduk() async {
    try {
      allProduk.value = await _produkServices.getAllProduk();
    } catch (e) {
      AppSnackbar.error('Gagal memuat produk');
    }
  }

  Future<void> selectTransaction(Map<String, dynamic> trxData) async {
    try {
      selectedTransaction.value = trxData;
      diskon.value = 0;

      final transaksi = trxData['transaksi'] as Transaksi;
      detailItems.value = await _detailServices
          .getDetailsWithProdukByTransaksiId(transaksi.id!);
    } catch (e) {
      AppSnackbar.error('Gagal memuat detail transaksi');
    }
  }

  void clearSelection() {
    selectedTransaction.value = null;
    detailItems.value = []; // ✅ FIX: Assign empty list instead of clear()
    diskon.value = 0;
    selectedProduk.value = null; // ✅ RESET produk selection
  }

  Future<void> addProdukToTransaction(Produk produk, int quantity) async {
    if (selectedTransaction.value == null || quantity <= 0) return;

    try {
      isLoading.value = true;
      final transaksi = selectedTransaction.value!['transaksi'] as Transaksi;
      final transaksiId = transaksi.id;
      final produkId = produk.id;

      if (transaksiId == null) {
        AppSnackbar.error(
          'ID Transaksi tidak valid. Harap pilih meja/transaksi lagi.',
        );
        return;
      }
      if (produkId == null) {
        AppSnackbar.error('ID Produk tidak valid.');
        return;
      }
      if (produk.stok < quantity) {
        AppSnackbar.warning(
          'Stok ${produk.namaProduk} hanya tersisa ${produk.stok}',
          title: 'Stok Tidak Cukup',
        );
        return;
      }

      final existingDetail = await _detailServices
          .getDetailByTransaksiAndProduk(transaksiId, produkId);

      if (existingDetail != null) {
        await _updateExistingProduk(existingDetail, produk, quantity);
      } else {
        await _addNewProduk(transaksi.id!, produk, quantity);
      }

      AppSnackbar.success('${produk.namaProduk} x$quantity ditambahkan');

      await loadAllProduk();
      await selectTransaction(selectedTransaction.value!);
    } catch (e) {
      AppSnackbar.error('Gagal menambahkan produk: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _updateExistingProduk(
    DetilTransaksi existingDetail,
    Produk produk,
    int quantity,
  ) async {
    final newQuantity = existingDetail.kuantitas + quantity;
    await _detailServices.updateKuantitas(existingDetail.id!, newQuantity);
    await _produkServices.kurangiStok(produk.id!, quantity);
  }

  Future<void> _addNewProduk(
    int transaksiId,
    Produk produk,
    int quantity,
  ) async {
    final detail = DetilTransaksi(
      transaksiId: transaksiId,
      produkId: produk.id!,
      kuantitas: quantity,
      hargaSaatTransaksi: produk.harga,
      subtotal: produk.harga * quantity,
    );

    await _detailServices.createDetailTransaksi(detail);
    await _produkServices.kurangiStok(produk.id!, quantity);
  }

  Future<void> removeItemFromTransaction(int detailId) async {
    try {
      isLoading.value = true;

      final detail = await _detailServices.getDetailTransaksiById(detailId);
      if (detail != null) {
        await _produkServices.tambahStok(detail.produkId, detail.kuantitas);
      }

      await _detailServices.deleteDetailTransaksi(detailId);
      AppSnackbar.success('Item dihapus');

      await selectTransaction(selectedTransaction.value!);
    } catch (e) {
      AppSnackbar.error('Gagal menghapus item');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateKuantitas(int detailId, int newQuantity) async {
    if (newQuantity <= 0) return;

    try {
      isLoading.value = true;

      final detail = await _detailServices.getDetailTransaksiById(detailId);
      if (detail == null) return;

      final diff = newQuantity - detail.kuantitas;

      if (diff > 0) {
        // Tambah quantity -> kurangi stok
        final produk = await _produkServices.getProdukById(detail.produkId);
        if (produk != null && produk.stok < diff) {
          AppSnackbar.warning('Stok tidak cukup');
          return;
        }
        await _produkServices.kurangiStok(detail.produkId, diff);
      } else if (diff < 0) {
        // Kurangi quantity -> tambah stok
        await _produkServices.tambahStok(detail.produkId, diff.abs());
      }

      await _detailServices.updateKuantitas(detailId, newQuantity);
      await loadAllProduk();
      await selectTransaction(selectedTransaction.value!);
    } catch (e) {
      AppSnackbar.error('Gagal update kuantitas');
    } finally {
      isLoading.value = false;
    }
  }

  void updateDiskon(double diskonPercent) {
    diskon.value = diskonPercent.clamp(0, 100);
  }

  void setCompliment() {
    diskon.value = 100;
  }

  BillingResult calculateBilling() {
    if (selectedTransaction.value == null) {
      return BillingResult.zero();
    }

    final transaksi = selectedTransaction.value!['transaksi'] as Transaksi;
    final totalSewa = transaksi.totalSewa;

    final totalFnB = detailItems.fold<double>(
      0,
      (sum, item) => sum + (item['subtotal'] as num).toDouble(),
    );

    final subtotal = totalSewa + totalFnB;
    final diskonAmount = subtotal * (diskon.value / 100);
    final afterDiskon = subtotal - diskonAmount;
    final pajakAmount = afterDiskon * (pajakPercent / 100);
    final grandTotal = afterDiskon + pajakAmount;

    return BillingResult(
      totalSewa: totalSewa,
      totalFnB: totalFnB,
      subtotal: subtotal,
      diskon: diskonAmount,
      afterDiskon: afterDiskon,
      pajak: pajakAmount,
      grandTotal: grandTotal,
    );
  }

  Future<void> prosesPayment({
    required MetodeBayar metodeBayar,
    required double nominalBayar,
  }) async {
    if (selectedTransaction.value == null) return;

    try {
      isLoading.value = true;

      final transaksi = selectedTransaction.value!['transaksi'] as Transaksi;
      final meja = selectedTransaction.value!['meja'] as Meja;
      final billing = calculateBilling();

      if (metodeBayar == MetodeBayar.tunai &&
          nominalBayar < billing.grandTotal) {
        AppSnackbar.warning('Nominal bayar kurang dari total');
        return;
      }

      await _transaksiServices.updateTransaksiBilling(
        id: transaksi.id!,
        totalSewa: billing.totalSewa,
        diskon: billing.diskon,
        pajak: billing.pajak,
        grandTotal: billing.grandTotal,
        metodeBayar: metodeBayar,
      );

      final updatedTrx = await _transaksiServices.getTransaksiById(
        transaksi.id!,
      );
      if (updatedTrx != null) {
        final finalTrx = Transaksi(
          id: updatedTrx.id,
          mejaId: updatedTrx.mejaId,
          userId: updatedTrx.userId,
          shiftId: updatedTrx.shiftId,
          waktuMulai: updatedTrx.waktuMulai,
          waktuSelesai: updatedTrx.waktuSelesai,
          totalSewa: updatedTrx.totalSewa,
          diskon: updatedTrx.diskon,
          pajak: updatedTrx.pajak,
          grandTotal: updatedTrx.grandTotal,
          metodeBayar: updatedTrx.metodeBayar,
          nominalBayar: billing.grandTotal, // ← SET nominalBayar
        );

        await _transaksiServices.updateTransaksi(finalTrx);
      }

      await _mejaServices.updateMejaStatus(meja.id!, StatusMeja.kosong);

      final kembalian = nominalBayar - billing.grandTotal;
      AppSnackbar.success(
        metodeBayar == MetodeBayar.tunai
            ? 'Kembalian: Rp ${kembalian.toStringAsFixed(0)}'
            : 'Pembayaran QRIS berhasil',
        title: 'Pembayaran Berhasil',
      );

      await loadAllTransactions();
      clearSelection();
    } catch (e) {
      AppSnackbar.error('Gagal memproses pembayaran: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> stopMeja() async {
    if (selectedTransaction.value == null) return;

    try {
      isLoading.value = true;

      final transaksi = selectedTransaction.value!['transaksi'] as Transaksi;
      final meja = selectedTransaction.value!['meja'] as Meja;

      final waktuSelesai = DateTime.now();
      await _transaksiServices.updateTransaksiWaktuSelesai(
        transaksi.id!,
        waktuSelesai,
      );

      final duration = waktuSelesai.difference(transaksi.waktuMulai);
      final tarifData = await _mejaServices.getMejaWithTarifById(meja.id!);
      final hargaPerJam =
          (tarifData?['harga_per_jam'] as num?)?.toDouble() ?? 0;

      if (hargaPerJam == 0) {
        throw Exception('Tarif tidak ditemukan');
      }

      final totalSewa = BillingUtils.hitungTotalSewaOpen(hargaPerJam, duration);

      final updatedTrx = Transaksi(
        id: transaksi.id,
        mejaId: transaksi.mejaId,
        userId: transaksi.userId,
        shiftId: transaksi.shiftId,
        waktuMulai: transaksi.waktuMulai,
        waktuSelesai: waktuSelesai,
        totalSewa: totalSewa,
        diskon: transaksi.diskon,
        pajak: transaksi.pajak,
        grandTotal: totalSewa,
        metodeBayar: transaksi.metodeBayar,
        nominalBayar: transaksi.nominalBayar,
      );

      await _transaksiServices.updateTransaksi(updatedTrx);
      await _mejaServices.updateMejaStatus(meja.id!, StatusMeja.billingSiap);

      AppSnackbar.success(
        'Meja ${meja.nomorMeja} dihentikan\n'
        'Durasi: ${duration.inHours}h ${duration.inMinutes % 60}m\n'
        'Total: Rp ${totalSewa.toStringAsFixed(0)}',
      );

      await loadAllTransactions();
      clearSelection();
    } catch (e) {
      AppSnackbar.error('Gagal menghentikan meja: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
