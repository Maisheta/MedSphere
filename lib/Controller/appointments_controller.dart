import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class AppointmentsController extends GetxController {
  final bool isDoctor;
  AppointmentsController({required this.isDoctor});

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  var isLoading = false.obs;
  var hasError = false.obs;
  var errorMessage = ''.obs;

  var appointments = <QueryDocumentSnapshot<Map<String, dynamic>>>[].obs;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  @override
  void onInit() {
    super.onInit();
    _startListening();
  }

  void _startListening() {
    final user = _auth.currentUser;
    if (user == null) {
      hasError.value = true;
      errorMessage.value = 'user_not_found'.tr;
      return;
    }

    isLoading.value = true;
    hasError.value = false;
    errorMessage.value = '';

    try {
      Query<Map<String, dynamic>> q = _firestore
          .collection('appointments')
          .where(isDoctor ? 'doctorId' : 'patientId', isEqualTo: user.uid);

      if (isDoctor) {}

      _sub = q.snapshots().listen(
        (snapshot) {
          appointments.value = snapshot.docs;
          isLoading.value = false;
          hasError.value = false;
        },
        onError: (err) {
          isLoading.value = false;
          hasError.value = true;
          errorMessage.value = (err?.toString() ?? 'error_occurred'.tr);
        },
      );
    } catch (e) {
      isLoading.value = false;
      hasError.value = true;
      errorMessage.value = e.toString();
    }
  }

  Future<void> cancelAppointment(String appointmentId) async {
    try {
      isLoading.value = true;
      await _firestore.collection('appointments').doc(appointmentId).delete();
    } catch (e) {
      Get.snackbar('error'.tr, 'error_occurred'.tr);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> acceptAppointment(String appointmentId) async {
    try {
      isLoading.value = true;
      await _firestore.collection('appointments').doc(appointmentId).update({
        'status': 'Accepted',
      });
    } catch (e) {
      Get.snackbar('error'.tr, 'error_occurred'.tr);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> rejectAppointment(String appointmentId) async {
    try {
      isLoading.value = true;
      await _firestore.collection('appointments').doc(appointmentId).update({
        'status': 'Rejected',
      });
    } catch (e) {
      Get.snackbar('error'.tr, 'error_occurred'.tr);
    } finally {
      isLoading.value = false;
    }
  }

  String localizedStatus(String? rawStatus) {
    if (rawStatus == null) return ''.tr;

    final map = {
      'Accepted'.tr: 'Accepted'.tr,
      'Pending'.tr: 'Pending'.tr,
      'Rejected'.tr: 'Rejected'.tr,
      'Cancelled'.tr: 'Cancelled'.tr,
      // fallback: try to use rawStatus as a key
    };
    return map[rawStatus] ?? rawStatus.tr;
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
