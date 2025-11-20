import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zoom_cashier/controller/meja_controller.dart';

class MejaPage extends StatelessWidget {
  const MejaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MejaController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Produk'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // TODO: Tambah produk dialog
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.allMeja.length,
          itemBuilder: (context, index) {
            final meja = controller.allMeja[index];
            return Card(
              child: ListTile(
                title: Text(meja.nomorMeja),
                subtitle: Text('Tipe Meja ${meja.tipeMeja} • Status: ${meja.status}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        // TODO: Edit produk
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }
}