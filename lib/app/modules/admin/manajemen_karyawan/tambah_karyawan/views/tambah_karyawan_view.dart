import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pakan_ayam/app/utils/app_colors.dart';
import 'package:pakan_ayam/app/utils/app_responsive.dart';
import 'package:pakan_ayam/app/utils/app_text.dart';
import 'package:pakan_ayam/app/widgets/admin/admin_bottom_navigation_view.dart';
import 'package:remixicon/remixicon.dart';
import '../controllers/tambah_karyawan_controller.dart';

class TambahKaryawanView extends GetView<TambahKaryawanController> {
  const TambahKaryawanView({super.key});

  @override
  Widget build(BuildContext context) {
    AppResponsive().init(context);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          'Tambah Karyawan',
          style: AppText.h5(color: AppColors.white),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: controller.showClearConfirmation,
            icon: const Icon(
              Remix.refresh_line,
              color: AppColors.white,
            ),
            tooltip: 'Reset Form',
          ),
        ],
        leading: IconButton(
            onPressed: Get.back,
            icon: Icon(
              Remix.arrow_left_s_line,
              color: AppColors.white,
            )),
      ),
      body: Obx(
        () => Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 100),
              child: _buildForm(context),
            ),
            if (controller.isLoading.value)
              Container(
                color: Colors.black.withOpacity(0.3),
                child: const Center(
                  child: CircularProgressIndicator(
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                ),
              ),
            _buildBottomButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    return Form(
      key: controller.formKey,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: AppResponsive.padding(horizontal: 4, vertical: 3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
              'Informasi Karyawan',
              'Lengkapi data karyawan baru',
              Remix.user_add_line,
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('Informasi Dasar'),
            const SizedBox(height: 16),
            _buildTextFormField(
              controller: controller.nameController,
              label: 'Nama Lengkap',
              hint: 'Masukkan nama lengkap',
              icon: Remix.user_line,
              isRequired: true,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Nama lengkap harus diisi';
                }
                if (value.length < 2) {
                  return 'Nama minimal 2 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildTextFormField(
              controller: controller.emailController,
              label: 'Email',
              hint: 'Masukkan alamat email',
              icon: Remix.mail_line,
              keyboardType: TextInputType.emailAddress,
              isRequired: true,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Email harus diisi';
                }
                if (!GetUtils.isEmail(value)) {
                  return 'Format email tidak valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildTextFormField(
              controller: controller.kontakController,
              label: 'Nomor Kontak',
              hint: 'Masukkan nomor HP/WhatsApp',
              icon: Remix.phone_line,
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value != null && value.isNotEmpty && value.length < 10) {
                  return 'Nomor kontak minimal 10 digit';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('Keamanan Akun'),
            const SizedBox(height: 16),
            Obx(() => _buildTextFormField(
                  controller: controller.passwordController,
                  label: 'Password',
                  hint: 'Masukkan password',
                  icon: Remix.lock_line,
                  isRequired: true,
                  obscureText: !controller.isPasswordVisible.value,
                  suffixIcon: IconButton(
                    onPressed: controller.togglePasswordVisibility,
                    icon: Icon(
                      controller.isPasswordVisible.value
                          ? Remix.eye_line
                          : Remix.eye_off_line,
                      color: Colors.grey[600],
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Password harus diisi';
                    }
                    if (value.length < 6) {
                      return 'Password minimal 6 karakter';
                    }
                    return null;
                  },
                )),
            const SizedBox(height: 16),
            Obx(() => _buildTextFormField(
                  controller: controller.confirmPasswordController,
                  label: 'Konfirmasi Password',
                  hint: 'Masukkan ulang password',
                  icon: Remix.lock_2_line,
                  isRequired: true,
                  obscureText: !controller.isConfirmPasswordVisible.value,
                  suffixIcon: IconButton(
                    onPressed: controller.toggleConfirmPasswordVisibility,
                    icon: Icon(
                      controller.isConfirmPasswordVisible.value
                          ? Remix.eye_line
                          : Remix.eye_off_line,
                      color: Colors.grey[600],
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Konfirmasi password harus diisi';
                    }
                    if (value != controller.passwordController.text) {
                      return 'Password tidak sama';
                    }
                    return null;
                  },
                )),
            const SizedBox(height: 24),
            _buildSectionTitle('Informasi Pribadi (Opsional)'),
            const SizedBox(height: 16),
            _buildTextFormField(
              controller: controller.alamatController,
              label: 'Alamat',
              hint: 'Masukkan alamat lengkap',
              icon: Remix.map_pin_line,
              maxLines: 3,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomButtons() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Get.back(),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Batal',
                    style: AppText.p(color: AppColors.primary),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: controller.submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Remix.user_add_line,
                        size: 18,
                        color: AppColors.white,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Tambah Karyawan',
                        style: AppText.p(color: Colors.white),
                      ),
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

  Widget _buildSectionHeader(String title, String subtitle, IconData icon) {
    return Container(
      padding: AppResponsive.padding(all: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppText.h5(),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppText.pSmall(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppText.h6(color: AppColors.dark),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool isRequired = false,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction textInputAction = TextInputAction.next,
    int maxLines = 1,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: '$label${isRequired ? ' *' : ''}',
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.primary),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  Widget _buildDatePicker() {
    return InkWell(
      onTap: () => controller.pickDate(Get.context!),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          children: [
            Icon(
              Remix.calendar_line,
              color: AppColors.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tanggal Lahir',
                    style: AppText.small(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 4),
                  Obx(() => Text(
                        controller.formattedSelectedDate,
                        style: AppText.p(
                          color: controller.selectedDate.value == null
                              ? Colors.grey[600]
                              : Colors.black,
                        ),
                      )),
                ],
              ),
            ),
            Icon(
              Remix.arrow_down_s_line,
              color: Colors.grey[600],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Icon(
                  Remix.user_2_line,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 12),
                Text(
                  'Jenis Kelamin',
                  style: AppText.small(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Obx(() => Column(
                children: controller.genderOptions.map((option) {
                  return RadioListTile<String>(
                    title: Text(
                      option['label']!,
                      style: AppText.p(),
                    ),
                    value: option['value']!,
                    groupValue: controller.selectedGender.value,
                    onChanged: (value) {
                      controller.selectedGender.value = value;
                    },
                    activeColor: AppColors.primary,
                    dense: true,
                  );
                }).toList(),
              )),
        ],
      ),
    );
  }
}
