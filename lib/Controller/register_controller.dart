import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:medsphere/home/main_navigation.dart';
import '../services/firebase_service.dart';

class RegisterController extends GetxController {
  var isLoading = false.obs;

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final specialtyController = TextEditingController();
  final medicalHistoryController = TextEditingController();
  final medicationsController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final formKey = GlobalKey<FormState>();

  var selectedRole = RxnString();

  // 🆕 دالة لمسح كل البيانات
  void clearForm() {
    firstNameController.clear();
    lastNameController.clear();
    specialtyController.clear();
    medicalHistoryController.clear();
    medicationsController.clear();
    emailController.clear();
    passwordController.clear();
    selectedRole.value = null;
  }

  Future<void> register() async {
    if (!formKey.currentState!.validate()) return;

    if (selectedRole.value == null) {
      Get.snackbar(
        'Error'.tr,
        'Please select a role (Doctor/Patient)'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isLoading.value = true;

    final firebaseService = FirebaseService();

    final errorMessage = await firebaseService.registerUser(
      email: emailController.text,
      password: passwordController.text,
      firstName: firstNameController.text,
      lastName: lastNameController.text,
      role: selectedRole.value!,
      specialty: selectedRole.value == 'doctor'
          ? specialtyController.text
          : null,
      medicalHistory: selectedRole.value == 'patient'
          ? medicalHistoryController.text
          : null,
      medications: selectedRole.value == 'patient'
          ? medicationsController.text
          : null,
    );

    isLoading.value = false;

    if (errorMessage == null) {
      Get.snackbar(
        'Success'.tr,
        'Registration Successful!'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
      Get.offAll(
        () => MainNavigation(isDoctor: selectedRole.value == 'doctor'),
      );
    } else {
      Get.snackbar(
        'Error'.tr,
        errorMessage,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
