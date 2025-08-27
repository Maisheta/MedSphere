import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:medsphere/Controller/register_controller.dart';
import '../auth/register.dart';

class ProfileController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final storage = GetStorage();
  var isLoading = false.obs;
  var errorMessage = ''.obs;
  var fullName = ''.obs;
  var role = ''.obs;
  var email = ''.obs;
  User? currentUser;

  @override
  void onInit() {
    super.onInit();
    _auth.authStateChanges().listen((user) {
      currentUser = user;
      if (currentUser != null) {
        fetchUserData();
      } else {
        clearUserData();
      }
    });
    currentUser = _auth.currentUser;
    if (currentUser != null) {
      fetchUserData();
    }
  }

  void clearUserData() {
    storage.remove('userData');
  }

  Future<void> fetchUserData() async {
    if (currentUser == null) return;
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final uid = currentUser!.uid;
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      final data = doc.data();
      if (data != null) {
        final firstName = data['firstName'] ?? '';
        final lastName = data['lastName'] ?? '';
        final userRole = data['role'] ?? '';
        fullName.value = '$firstName $lastName';
        role.value = userRole;
        email.value = currentUser!.email ?? '';
      } else {
        errorMessage.value = 'no_data'.tr;
      }
    } catch (e) {
      errorMessage.value = 'error_occurred'.tr;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout(BuildContext context) async {
    if (Get.isRegistered<RegisterController>()) {
      Get.find<RegisterController>().clearForm();
    }
    await _auth.signOut();
    await storage.write('isLoggedIn', false);
    await storage.remove('seenOnBoarding');
    clearUserData();
    await GetStorage().write('isLoggedIn', false);
    await GetStorage().remove('seenOnBoarding');
    clearUserData();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => RegisterScreen()),
    );
  }
}
