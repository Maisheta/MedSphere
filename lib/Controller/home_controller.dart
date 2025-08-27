import 'dart:async';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomeController extends GetxController {
  var isLoading = false.obs;
  var hasError = false.obs;
  var errorMessage = ''.obs;

  var doctorList = <QueryDocumentSnapshot<Map<String, dynamic>>>[].obs;
  var appointments = <QueryDocumentSnapshot<Map<String, dynamic>>>[].obs;
  var specializations = <String>[].obs;

  final currentUser = FirebaseAuth.instance.currentUser;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _doctorSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _appointmentsSub;

  @override
  void onInit() {
    super.onInit();
    fetchSpecializations();
  }

  void fetchDoctors({String? category, String? specialization}) {
    isLoading.value = true;
    hasError.value = false;
    errorMessage.value = '';

    try {
      var query = FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'doctor');

      _doctorSub?.cancel();
      _doctorSub = query.snapshots().listen(
        (snapshot) {
          final docs = snapshot.docs.where((doc) {
            final data = doc.data();
            if (category != null && data['category'] != category) return false;
            if (specialization != null &&
                data['specialty']?.toLowerCase() !=
                    specialization.toLowerCase()) {
              return false;
            }
            return true;
          }).toList();

          doctorList.value = docs;
          isLoading.value = false;

          if (docs.isEmpty) {
            hasError.value = true;
            errorMessage.value = 'no_doctors_found'.tr;
          }
        },
        onError: (err) {
          isLoading.value = false;
          hasError.value = true;
          errorMessage.value = err?.toString() ?? 'error_occurred'.tr;
        },
      );
    } catch (e) {
      isLoading.value = false;
      hasError.value = true;
      errorMessage.value = e.toString();
    }
  }

  Future<void> fetchSpecializations() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'doctor')
          .get();

      final specs = snapshot.docs
          .map((doc) => doc.data()['specialty'])
          .where((s) => s != null && s is String && s.trim().isNotEmpty)
          .toSet()
          .toList();

      specializations.value = specs.cast<String>();
    } catch (e) {
      print('Error fetching specializations: $e');
    }
  }

  void fetchAppointments({String? status}) {
    if (currentUser == null) {
      hasError.value = true;
      errorMessage.value = 'user_not_found'.tr;
      return;
    }

    isLoading.value = true;
    hasError.value = false;
    errorMessage.value = '';

    try {
      var query = FirebaseFirestore.instance
          .collection('appointments')
          .where('doctorId', isEqualTo: currentUser!.uid);

      _appointmentsSub?.cancel();
      _appointmentsSub = query.snapshots().listen(
        (snapshot) {
          final docs = snapshot.docs.where((doc) {
            final data = doc.data();
            return status == null || data['status'] == status;
          }).toList();

          appointments.value = docs;
          isLoading.value = false;

          if (docs.isEmpty) {
            hasError.value = true;
            errorMessage.value = 'no_appointments_found'.tr;
          }
        },
        onError: (err) {
          isLoading.value = false;
          hasError.value = true;
          errorMessage.value = err?.toString() ?? 'error_occurred'.tr;
        },
      );
    } catch (e) {
      isLoading.value = false;
      hasError.value = true;
      errorMessage.value = e.toString();
    }
  }

  @override
  void onClose() {
    _doctorSub?.cancel();
    _appointmentsSub?.cancel();
    super.onClose();
  }
}
