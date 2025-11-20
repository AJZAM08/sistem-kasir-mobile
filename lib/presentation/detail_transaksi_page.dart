// ignore_for_file: unused_local_variable

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zoom_cashier/controller/detail_transaksi_controller.dart';
import 'package:zoom_cashier/controller/transaksi_controller.dart';
import 'package:zoom_cashier/model/meja_model.dart';
import 'package:zoom_cashier/model/produk_model.dart';
import 'package:zoom_cashier/model/transaksi_model.dart';
import 'package:zoom_cashier/presentation/components/custom_sidebar.dart';
import 'package:zoom_cashier/presentation/components/custom_transaction_card.dart';

class DetailTransaksi extends StatefulWidget {
  const DetailTransaksi({super.key});

  @override
  State<DetailTransaksi> createState() => _DetailTransaksiState();
}

class _DetailTransaksiState extends State<DetailTransaksi> with SingleTickerProviderStateMixin {
  late final DetailTransaksiController controller = Get.find<DetailTransaksiController>();
  late final TransaksiController transaksiController = Get.find<TransaksiController>();
  late TabController _tabController;
  Timer? _uiTimer;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _uiTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _uiTimer?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                _buildHeader(),
                _buildTabBar(),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [_buildActiveTab(), _buildBillingTab()],
                  ),
                ),
              ],
            ),
          ),
          Obx(() => controller.selectedTransaction.value != null 
              ? _buildSidebar() 
              : const SizedBox.shrink()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Detail Transaksi',
                style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Monitor transaksi aktif dan proses pembayaran',
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
          IconButton(
            onPressed: controller.loadAllTransactions,
            icon: const Icon(Icons.refresh),
            style: IconButton.styleFrom(
              backgroundColor: Colors.blue[50],
              foregroundColor: Colors.blue[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: Obx(() => TabBar(
        controller: _tabController,
        labelColor: Colors.blue[700],
        unselectedLabelColor: Colors.grey[600],
        indicatorColor: Colors.blue[700],
        labelStyle: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
        tabs: [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.play_circle_outline),
                const SizedBox(width: 8),
                Text('Sedang Main (${controller.activeTransactions.length})'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.receipt_long),
                const SizedBox(width: 8),
                Text('Billing Ready (${controller.billingReadyTransactions.length})'),
              ],
            ),
          ),
        ],
      )),
    );
  }

  Widget _buildActiveTab() {
    return Obx(() {
      if (controller.isLoading.value && controller.activeTransactions.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      return Column(
        children: [
          // Section 1: Meja List (Fixed Overflow)
          Container(
            height: 200,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.table_restaurant, color: Colors.blue[700], size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Pilih Meja',
                      style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    Obx(() => controller.selectedTransaction.value != null
                        ? Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.blue[50],
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.blue[200]!),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check_circle, color: Colors.blue[700], size: 16),
                                const SizedBox(width: 6),
                                Text(
                                  'Meja ${(controller.selectedTransaction.value!['meja'] as Meja).nomorMeja} dipilih',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.blue[700],
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink()),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: controller.activeTransactions.isEmpty
                      ? _buildEmptyState(
                          icon: Icons.sports_esports,
                          title: 'Belum Ada Meja Main',
                          subtitle: 'Mulai transaksi dari menu Transaksi',
                        )
                      : ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: controller.activeTransactions.length,
                          itemBuilder: (context, index) {
                            final data = controller.activeTransactions[index];
                            final transaksi = data['transaksi'] as Transaksi;
                            final meja = data['meja'] as Meja;
                            final hargaPerJam = transaksiController.getTarifForMeja(meja)?.hargaPerJam;
                            final isSelected = controller.selectedTransaction.value?['transaksi']?.id == transaksi.id;

                            return Container(
                              width: 450,
                              margin: const EdgeInsets.only(right: 12),
                              child: TransactionCardWidget(
                                data: data,
                                isActive: true,
                                isSelected: isSelected,
                                onTap: () => controller.selectTransaction(data),
                                hargaPerJam: hargaPerJam,
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),

          // Divider
          Container(
            height: 2,
            color: Colors.grey[300],
            margin: const EdgeInsets.symmetric(horizontal: 24),
          ),

          // Section 2: Produk Grid
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.fastfood, color: Colors.orange[700], size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Tambah Produk',
                        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 12),
                      Obx(() => controller.selectedTransaction.value == null
                          ? Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.orange[50],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Pilih meja terlebih dahulu',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: Colors.orange[700],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            )
                          : const SizedBox.shrink()),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: Obx(() => controller.allProduk.isEmpty
                        ? _buildEmptyState(
                            icon: Icons.inventory_2,
                            title: 'Produk Kosong',
                            subtitle: 'Belum ada produk tersedia',
                          )
                        : GridView.builder(
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              childAspectRatio: 1,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                            itemCount: controller.allProduk.length,
                            itemBuilder: (context, index) => _buildProdukCard(controller.allProduk[index]),
                          )),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildBillingTab() {
    return Obx(() {
      if (controller.isLoading.value && controller.billingReadyTransactions.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.billingReadyTransactions.isEmpty) {
        return _buildEmptyState(
          icon: Icons.receipt,
          title: 'Belum Ada Billing',
          subtitle: 'Stop meja untuk memproses pembayaran',
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: controller.billingReadyTransactions.length,
        itemBuilder: (context, index) {
          final data = controller.billingReadyTransactions[index];
          final meja = data['meja'] as Meja;
          final hargaPerJam = transaksiController.getTarifForMeja(meja)?.hargaPerJam;
          final isSelected = controller.selectedTransaction.value?['transaksi']?.id == 
                           (data['transaksi'] as Transaksi).id;

          return TransactionCardWidget(
            data: data,
            isActive: false,
            isSelected: isSelected,
            onTap: () => controller.selectTransaction(data),
            hargaPerJam: hargaPerJam,
          );
        },
      );
    });
  }

  Widget _buildProdukCard(Produk produk) {
    return Obx(() {
      final isDisabled = controller.selectedTransaction.value == null;
      final isOutOfStock = produk.stok <= 0;

      return Opacity(
        opacity: (isDisabled || isOutOfStock) ? 0.5 : 1.0,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: (isDisabled || isOutOfStock) 
                ? null 
                : () => controller.addProdukToTransaction(produk, 1),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 3,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                      child: Image.network(
                        produk.gambarUrl ?? '',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey[200],
                          child: Icon(Icons.fastfood, size: 40, color: Colors.grey[400]),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            produk.namaProduk,
                            style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Rp ${produk.harga.toStringAsFixed(0)}',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: Colors.blue[700],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Row(
                            children: [
                              Icon(
                                Icons.inventory_2,
                                size: 10,
                                color: isOutOfStock ? Colors.red : Colors.grey[600],
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  isOutOfStock ? 'Habis' : 'Stok: ${produk.stok}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 9,
                                    color: isOutOfStock ? Colors.red : Colors.grey[600],
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildSidebar() {
    final data = controller.selectedTransaction.value!;
    final transaksi = data['transaksi'] as Transaksi;
    final meja = data['meja'] as Meja;
    final isActive = transaksi.waktuSelesai == null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 400,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(-5, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade700, Colors.blue.shade900],
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Meja ${meja.nomorMeja}',
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        isActive ? 'Sedang Main' : 'Billing Ready',
                        style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: controller.clearSelection,
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OrderListSection(controller: controller),
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 24),
                  BillingSection(controller: controller),
                  const SizedBox(height: 24),
                  ActionButtonsSection(
                    controller: controller,
                    isActive: isActive,
                    onShowPaymentDialog: _showPaymentDialog,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showPaymentDialog() {
    final nominalController = TextEditingController();
    final selectedMethod = Rx<MetodeBayar?>(null);
    final billing = controller.calculateBilling();
    final grandTotal = billing.grandTotal;
    final orderId = '#billiard-${DateTime.now().millisecondsSinceEpoch}';
    
    // Screen 1: Pilihan Metode Pembayaran
    Get.dialog(
      Dialog(
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.payment, color: Colors.blue),
                      const SizedBox(width: 8),
                      Text(
                        'midtrans',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total',
                    style: GoogleFonts.poppins(color: Colors.grey),
                  ),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Pay withing ',
                          style: GoogleFonts.poppins(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        TextSpan(
                          text: '23:59:56',
                          style: GoogleFonts.poppins(
                            color: Colors.blue,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Rp. ${grandTotal.toStringAsFixed(0)}',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      // Show details
                    },
                    child: Text(
                      'Details',
                      style: GoogleFonts.poppins(color: Colors.blue),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Order ID $orderId',
                style: GoogleFonts.poppins(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              // Tunai Option
              InkWell(
                onTap: () {
                  Get.back();
                  _showCashPaymentDialog(grandTotal, orderId);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.account_balance_wallet),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tunai',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              'Bayar dengan uang tunai',
                              style: GoogleFonts.poppins(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
              const Divider(),
              // QRIS Option
              InkWell(
                onTap: () {
                  Get.back();
                  _showQRISPaymentDialog(grandTotal, orderId);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Image.asset(
                          'assets/gopay_icon.png', // Sesuaikan dengan icon Anda
                          width: 24,
                          height: 24,
                          errorBuilder: (_, __, ___) => const Icon(Icons.qr_code),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'GoPay/other e-Wallets',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              'Scan QR code using GoPay or other e-wallets',
                              style: GoogleFonts.poppins(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Screen 2a: Cash Payment Dialog
  void _showCashPaymentDialog(double grandTotal, String orderId) {
    final nominalController = TextEditingController();
    final kembalian = 0.0.obs;

    Get.dialog(
      Dialog(
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.payment, color: Colors.blue),
                      const SizedBox(width: 8),
                      Text(
                        'midtrans',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Total',
                style: GoogleFonts.poppins(color: Colors.grey),
              ),
              Text(
                'Rp. ${grandTotal.toStringAsFixed(0)}',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Order ID $orderId',
                style: GoogleFonts.poppins(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Pembayaran Tunai',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nominalController,
                keyboardType: TextInputType.number,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Nominal Bayar',
                  border: const OutlineInputBorder(),
                  prefixText: 'Rp ',
                  labelStyle: GoogleFonts.poppins(),
                ),
                onChanged: (value) {
                  final nominal = double.tryParse(value) ?? 0;
                  kembalian.value = nominal - grandTotal;
                },
              ),
              const SizedBox(height: 16),
              Obx(() => Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: kembalian.value < 0 ? Colors.red[50] : Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kembalian',
                      style: GoogleFonts.poppins(
                        color: Colors.grey[700],
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      'Rp ${kembalian.value > 0 ? kembalian.value.toStringAsFixed(0) : '0'}',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: kembalian.value < 0 ? Colors.red : Colors.green,
                      ),
                    ),
                  ],
                ),
              )),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        'Batal',
                        style: GoogleFonts.poppins(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Obx(() => ElevatedButton(
                      onPressed: kembalian.value >= 0
                          ? () {
                              final nominal = double.tryParse(nominalController.text) ?? 0;
                              Get.back();
                              controller.prosesPayment(
                                metodeBayar: MetodeBayar.tunai,
                                nominalBayar: nominal,
                              );
                              _showSuccessDialog(grandTotal, orderId);
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.blue,
                      ),
                      child: Text(
                        'Proses',
                        style: GoogleFonts.poppins(color: Colors.white),
                      ),
                    )),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Screen 2b: QRIS Payment Dialog
  void _showQRISPaymentDialog(double grandTotal, String orderId) {
    Get.dialog(
      Dialog(
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.payment, color: Colors.blue),
                      const SizedBox(width: 8),
                      Text(
                        'midtrans',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total',
                    style: GoogleFonts.poppins(color: Colors.grey),
                  ),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Pay withing ',
                          style: GoogleFonts.poppins(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        TextSpan(
                          text: '23:59:56',
                          style: GoogleFonts.poppins(
                            color: Colors.blue,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Rp. ${grandTotal.toStringAsFixed(0)}',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      'Details',
                      style: GoogleFonts.poppins(color: Colors.blue),
                    ),
                  ),
                ],
              ),
              Text(
                'Order ID $orderId',
                style: GoogleFonts.poppins(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  const Icon(Icons.chat_bubble_outline, color: Colors.blue),
                  const SizedBox(width: 8),
                  const Icon(Icons.shopping_bag_outlined, color: Colors.blue),
                  const SizedBox(width: 16),
                  Text(
                    'GoPay/GoPay Later',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 200,
                        height: 200,
                        color: Colors.grey[200],
                        child: const Center(
                          child: Icon(
                            Icons.qr_code,
                            size: 150,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.help_outline, size: 16, color: Colors.blue),
                  const SizedBox(width: 4),
                  Text(
                    'How to pay',
                    style: GoogleFonts.poppins(
                      color: Colors.blue,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  'Download QRIS',
                  style: GoogleFonts.poppins(),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  Get.back();
                  controller.prosesPayment(
                    metodeBayar: MetodeBayar.qris,
                    nominalBayar: grandTotal,
                  );
                  _showSuccessDialog(grandTotal, orderId);
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blue,
                ),
                child: Text(
                  'Check Status',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Screen 3: Success Dialog
  void _showSuccessDialog(double grandTotal, String orderId) {
    Get.dialog(
      Dialog(
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.teal,
                  borderRadius: BorderRadius.circular(40),
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 50,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Payment successful',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 32),
              Container(
                height: 3,
                width: 60,
                decoration: BoxDecoration(
                  color: Colors.teal,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Rp. ${grandTotal.toStringAsFixed(0)}',
                style: GoogleFonts.poppins(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Order ID $orderId',
                style: GoogleFonts.poppins(
                  color: Colors.grey,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Close in 3 second',
                style: GoogleFonts.poppins(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.blue,
                  ),
                  child: Text(
                    'OK',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    // Auto close after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
    });
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 50, color: Colors.grey[400]),
          const SizedBox(height: 12),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}