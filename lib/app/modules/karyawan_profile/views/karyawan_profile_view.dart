import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/karyawan_profile_controller.dart';

class KaryawanProfileView extends GetView<KaryawanProfileController> {
  const KaryawanProfileView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KaryawanProfileView'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          'KaryawanProfileView is working',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
