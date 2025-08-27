import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../Controller/home_controller.dart';

class HomeScreen extends StatefulWidget {
  final bool isDoctor;

  const HomeScreen({super.key, required this.isDoctor});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final HomeController controller = Get.put(HomeController());
  late TabController _tabController;
  final currentUser = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: widget.isDoctor ? 2 : 1,
      vsync: this,
    );
    if (!widget.isDoctor) {
      controller.fetchDoctors();
      controller.fetchSpecializations();
    } else {
      controller.fetchAppointments();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(
          widget.isDoctor ? 'Doctor_Dashboard'.tr : 'Find_Doctor'.tr,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF535DC0),
        elevation: 0,
      ),
      body: Form(key: _formKey, child: _buildHomeContent()),
    );
  }

  Widget _buildHomeContent() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 16),
        if (!widget.isDoctor)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: Color(0xFF535DC0)),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search by name or specialty...'.tr,
                      border: InputBorder.none,
                      hintStyle: const TextStyle(color: Colors.grey),
                    ),
                    onChanged: (value) {},
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        if (!widget.isDoctor)
          Obx(() {
            final specs = controller.specializations;
            return Column(
              children: [
                TabBar(
                  controller: _tabController = TabController(
                    length: specs.length + 1, // +1 for "All"
                    vsync: this,
                  ),
                  isScrollable: true,
                  labelColor: const Color(0xFF535DC0),
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: const Color(0xFF535DC0),
                  labelStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  tabs: [
                    Tab(text: 'All'.tr),
                    ...specs.map((spec) => Tab(text: spec)),
                  ],
                ),
                SizedBox(
                  height: 480,
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildDoctorList(),
                      ...specs.map(
                        (spec) => _buildDoctorList(specialization: spec),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }),
        if (widget.isDoctor) ...[
          const SizedBox(height: 16),
          Text(
            'Appointments'.tr,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF535DC0),
            ),
          ),
          const SizedBox(height: 10),
          _buildDoctorPendingList(),
        ],
      ],
    );
  }

  Widget _buildDoctorList({String? category, String? specialization}) {
    return Obx(() {
      final filteredDoctors = controller.doctorList.where((doc) {
        final data = doc.data() as Map<String, dynamic>;
        if (category != null && data['category'] != category) return false;
        if (specialization != null &&
            data['specialty']?.toLowerCase() != specialization.toLowerCase()) {
          return false;
        }
        return true;
      }).toList();
      if (controller.isLoading.value) {
        return _buildShimmerLoading();
      }
      if (controller.hasError.value) {
        return _buildErrorState('Something went wrong!'.tr);
      }
      if (filteredDoctors.isEmpty) {
        return _buildEmptyState('No doctors found.'.tr);
      }
      return ListView.builder(
        itemCount: filteredDoctors.length,
        itemBuilder: (context, index) {
          final doc = filteredDoctors[index];
          final data = doc.data() as Map<String, dynamic>;
          return FutureBuilder<QuerySnapshot>(
            future: FirebaseFirestore.instance
                .collection('appointments')
                .where('doctorId', isEqualTo: doc.id)
                .where('patientId', isEqualTo: controller.currentUser!.uid)
                .get(),
            builder: (context, snap) {
              bool isBooked = false;
              String? appointmentId;
              if (snap.hasData && snap.data!.docs.isNotEmpty) {
                isBooked = true;
                appointmentId = snap.data!.docs.first.id;
              }
              return _buildDoctorCard(
                doc.id,
                context,
                (data['firstName'] ?? '') + ' ' + (data['lastName'] ?? ''),
                data['specialty'] ?? 'General',
                4.5,
                '5 years',
                data['image'] ?? 'https://via.placeholder.com/50',
                isBooked,
                appointmentId,
              );
            },
          );
        },
      );
    });
  }

  Widget _buildDoctorCard(
    String doctorId,
    BuildContext context,
    String name,
    String details,
    double rating,
    String experience,
    String imageUrl,
    bool isBooked,
    String? appointmentId,
  ) {
    return Card(
      margin: EdgeInsets.symmetric(
        vertical: MediaQuery.of(context).size.height * 0.01,
      ),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE0E4EC), width: 1),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            colors: [Colors.white, Color(0xFFF8FAFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: CircleAvatar(
            radius: 25,
            backgroundColor: const Color(0xFF535DC0),
            child: ClipOval(
              child: Image.network(
                imageUrl,
                width: 50,
                height: 50,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Center(
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : 'U',
                      style: const TextStyle(
                        fontSize: 20,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          title: Text(
            name,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: Color(0xFF535DC0),
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                details,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              Row(
                children: [
                  const Icon(Icons.star, size: 16, color: Colors.amber),
                  Text(
                    '$rating',
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    experience,
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
          trailing: ElevatedButton.icon(
            onPressed: () async {
              if (isBooked && appointmentId != null) {
                await FirebaseFirestore.instance
                    .collection('appointments')
                    .doc(appointmentId)
                    .delete();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Booking cancelled.'.tr,
                      style: const TextStyle(color: Colors.white),
                    ),
                    backgroundColor: Colors.black87,
                  ),
                );
                setState(() {});
              } else {
                await FirebaseFirestore.instance
                    .collection('appointments')
                    .add({
                      'patientId': currentUser!.uid,
                      'doctorId': doctorId,
                      'date': DateTime.now().toIso8601String(),
                      'status': 'Pending',
                    });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Booking request sent successfully!'.tr,
                      style: const TextStyle(color: Colors.white),
                    ),
                    backgroundColor: Colors.black87,
                  ),
                );
                setState(() {});
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isBooked
                  ? Colors.redAccent
                  : const Color(0xFF535DC0),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            icon: Icon(isBooked ? Icons.cancel : Icons.book, size: 18),
            label: Text(
              isBooked ? 'Cancel'.tr : 'Book Now'.tr,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDoctorPendingList() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return _buildEmptyState('No user'.tr);
    }
    final stream = FirebaseFirestore.instance
        .collection('appointments')
        .where('doctorId', isEqualTo: user.uid)
        .where('status', isEqualTo: 'Pending')
        .snapshots();
    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return _buildShimmerLoading();
        }
        if (!snap.hasData || snap.data!.docs.isEmpty) {
          return _buildEmptyState('No appointments found.'.tr);
        }
        final docs = snap.data!.docs;
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final appointmentDoc = docs[index];
            final apptData = appointmentDoc.data() as Map<String, dynamic>;
            final patientId = apptData['patientId'] as String?;
            final appointmentId = appointmentDoc.id;
            final date = apptData['date'] ?? '';
            if (patientId == null) {
              return const SizedBox();
            }
            return FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance
                  .collection('users')
                  .doc(patientId)
                  .get(),
              builder: (context, patientSnap) {
                if (!patientSnap.hasData) {
                  return const SizedBox();
                }
                final patientData =
                    patientSnap.data!.data() as Map<String, dynamic>?;
                final firstName = patientData?['firstName'] ?? '';
                final lastName = patientData?['lastName'] ?? '';
                final imageUrl =
                    patientData?['image'] ?? 'https://via.placeholder.com/50';
                return _buildDoctorPendingCard(
                  patientName: '$firstName $lastName'.trim(),
                  date: date,
                  imageUrl: imageUrl,
                  appointmentId: appointmentId,
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildDoctorPendingCard({
    required String patientName,
    required String date,
    required String imageUrl,
    required String appointmentId,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE0E4EC), width: 1),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            colors: [Colors.white, Color(0xFFF8FAFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: CircleAvatar(
            radius: 25,
            backgroundColor: const Color(0xFF535DC0),
            child: ClipOval(
              child: Image.network(
                imageUrl,
                width: 50,
                height: 50,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Center(
                    child: Text(
                      patientName.isNotEmpty
                          ? patientName[0].toUpperCase()
                          : 'U',
                      style: const TextStyle(
                        fontSize: 20,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          title: Text(
            patientName.isNotEmpty ? patientName : 'User Name',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: Color(0xFF535DC0),
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Date: $date'.tr,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              Text(
                'status: Pending'.tr,
                style: const TextStyle(fontSize: 14, color: Colors.orange),
              ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton.icon(
                onPressed: () async {
                  await FirebaseFirestore.instance
                      .collection('appointments')
                      .doc(appointmentId)
                      .update({'status': 'Accepted'});
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Appointment Accepted!'.tr,
                        style: const TextStyle(color: Colors.white),
                      ),
                      backgroundColor: Colors.black87,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                ),
                icon: const Icon(Icons.check, size: 18),
                label: Text('Accept'.tr, style: const TextStyle(fontSize: 14)),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () async {
                  await FirebaseFirestore.instance
                      .collection('appointments')
                      .doc(appointmentId)
                      .update({'status': 'Rejected'});
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Appointment Rejected!'.tr,
                        style: const TextStyle(color: Colors.white),
                      ),
                      backgroundColor: Colors.black87,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                ),
                icon: const Icon(Icons.close, size: 18),
                label: Text('Reject'.tr, style: const TextStyle(fontSize: 14)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              leading: const CircleAvatar(radius: 25),
              title: Container(height: 16, width: 100, color: Colors.white),
              subtitle: Container(height: 14, width: 150, color: Colors.white),
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorState(String errorMessage) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
          const SizedBox(height: 16),
          Text(
            errorMessage,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              Get.delete<HomeController>();
              Get.put(HomeController());
              if (!widget.isDoctor) {
                controller.fetchDoctors();
                controller.fetchSpecializations();
              } else {
                controller.fetchAppointments();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF535DC0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'retry'.tr,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.event_busy, size: 48, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientList({String? status}) {
    controller.fetchAppointments(status: status);
    return Obx(() {
      if (controller.isLoading.value) {
        return _buildShimmerLoading();
      }
      if (controller.hasError.value) {
        return _buildErrorState('Something went wrong!'.tr);
      }
      if (controller.appointments.isEmpty) {
        return _buildEmptyState('No appointments found.'.tr);
      }
      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: controller.appointments.length,
        itemBuilder: (context, index) {
          final doc = controller.appointments[index];
          final data = doc.data() as Map<String, dynamic>;
          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance
                .collection('users')
                .doc(data['patientId'])
                .get(),
            builder: (context, patientSnap) {
              if (!patientSnap.hasData) {
                return const SizedBox();
              }
              final patientData =
                  patientSnap.data!.data() as Map<String, dynamic>;
              return _buildPatientCard(
                "${patientData['firstName'] ?? ''} ${patientData['lastName'] ?? ''}",
                data['date'] ?? '',
                data['status'] ?? '',
                patientData['image'] ?? 'https://via.placeholder.com/50',
                doc.id,
              );
            },
          );
        },
      );
    });
  }

  Widget _buildPatientCard(
    String name,
    String date,
    String status,
    String imageUrl,
    String appointmentId,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE0E4EC), width: 1),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            colors: [Colors.white, Color(0xFFF8FAFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: CircleAvatar(
            radius: 25,
            backgroundColor: const Color(0xFF535DC0),
            child: ClipOval(
              child: Image.network(
                imageUrl,
                width: 50,
                height: 50,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Center(
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : 'U',
                      style: const TextStyle(
                        fontSize: 20,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          title: Text(
            name,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: Color(0xFF535DC0),
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Date: $date'.tr,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              Text(
                '${'status'.tr}: $status',
                style: TextStyle(
                  fontSize: 14,
                  color: status == 'Accepted'
                      ? Colors.green
                      : status == 'Cancelled' || status == 'Rejected'
                      ? Colors.red
                      : Colors.orange,
                ),
              ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton.icon(
                onPressed: () async {
                  await FirebaseFirestore.instance
                      .collection('appointments')
                      .doc(appointmentId)
                      .update({'status': 'Accepted'});
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Appointment Accepted!'.tr,
                        style: const TextStyle(color: Colors.white),
                      ),
                      backgroundColor: Colors.black87,
                    ),
                  );
                  controller.fetchAppointments();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                ),
                icon: const Icon(Icons.check, size: 18),
                label: Text('Accept'.tr, style: const TextStyle(fontSize: 14)),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () async {
                  await FirebaseFirestore.instance
                      .collection('appointments')
                      .doc(appointmentId)
                      .delete();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Appointment deleted!'.tr,
                        style: const TextStyle(color: Colors.white),
                      ),
                      backgroundColor: Colors.black87,
                    ),
                  );
                  controller.fetchAppointments();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                ),
                icon: const Icon(Icons.cancel, size: 18),
                label: Text('Cancel'.tr, style: const TextStyle(fontSize: 14)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
