import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pakan_ayam/app/utils/app_colors.dart';
import 'package:pakan_ayam/app/utils/app_responsive.dart';
import 'package:pakan_ayam/app/utils/app_text.dart';
import '../controllers/login_controller.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    AppResponsive().init(context);

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: AppResponsive.padding(horizontal: 6, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: AppResponsive.h(4)),
                Text(
                  'Selamat Datang\nKembali!',
                  style: AppText.h3(color: Colors.white),
                ),
                SizedBox(height: AppResponsive.h(2)),
                Text(
                  'Silahkan masuk menggunakan email dan password anda',
                  style: AppText.p(color: Colors.white.withOpacity(0.9)),
                ),
                SizedBox(height: AppResponsive.h(5)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: AppResponsive.padding(left: 2, bottom: 0.5),
                      child: Text(
                        'Email',
                        style: AppText.small(color: Colors.white),
                      ),
                    ),
                    Container(
                      height: AppResponsive.h(7),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: TextField(
                        controller: controller.emailController,
                        cursorColor: AppColors.secondary,
                        style: AppText.p(color: Colors.white),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          contentPadding: AppResponsive.padding(
                              horizontal: 3, vertical: 1.5),
                          hintText: 'Masukkan email',
                          hintStyle:
                              AppText.p(color: Colors.white.withOpacity(0.5)),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppResponsive.h(3)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: AppResponsive.padding(left: 2, bottom: 0.5),
                      child: Text(
                        'Kata Sandi',
                        style: AppText.small(color: Colors.white),
                      ),
                    ),
                    Container(
                      height: AppResponsive.h(7),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: TextField(
                        controller: controller.passwordController,
                        obscureText: true,
                        cursorColor: AppColors.secondary,
                        style: AppText.p(color: Colors.white),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          contentPadding: AppResponsive.padding(
                              horizontal: 3, vertical: 1.5),
                          hintText: 'Masukkan kata sandi',
                          hintStyle:
                              AppText.p(color: Colors.white.withOpacity(0.5)),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppResponsive.h(4)),
                SizedBox(
                  width: double.infinity,
                  height: AppResponsive.h(6),
                  child: ElevatedButton(
                    onPressed: () => controller.login(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    child: controller.isLoading.value
                        ? CircularProgressIndicator(
                            color: AppColors.white,
                          )
                        : Text(
                            'Masuk',
                            style: AppText.button(color: AppColors.primary),
                          ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
