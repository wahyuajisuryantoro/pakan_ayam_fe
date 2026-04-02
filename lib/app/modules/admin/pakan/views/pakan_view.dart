import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/pakan_controller.dart';

class PakanView extends GetView<PakanController> {
  const PakanView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PakanView'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          'PakanView is working',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
