import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../Controller/appointments_controller.dart';

class AppointmentsScreen extends StatefulWidget {
  final bool isDoctor;

  const AppointmentsScreen({super.key, required this.isDoctor});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  late final AppointmentsController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(AppointmentsController(isDoctor: widget.isDoctor));
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(
          'Appointments'.tr,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF535DC0),
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Obx(() {
            if (controller.isLoading.value) {
              return _buildShimmerLoading();
            }
            if (controller.hasError.value) {
              return _buildErrorState(controller.errorMessage.value);
            }
            if (controller.appointments.isEmpty) {
              return _buildEmptyState();
            }
            final acceptedAppointments = controller.appointments
                .where((doc) => (doc.data()['status'] ?? '') == 'Accepted')
                .toList();

            if (acceptedAppointments.isEmpty) {
              return _buildEmptyState();
            }

            return ListView.builder(
              itemCount: acceptedAppointments.length,
              itemBuilder: (context, index) {
                final appointment = acceptedAppointments[index];
                final data = appointment.data();
                final status = data['status'] as String?;
                final date = data['date'] as String? ?? '';
                final appointmentId = appointment.id;
                final counterpartId = widget.isDoctor
                    ? data['patientId'] as String?
                    : data['doctorId'] as String?;

                return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                  future: FirebaseFirestore.instance
                      .collection('users')
                      .doc(counterpartId)
                      .get(),
                  builder: (context, userSnapshot) {
                    if (!userSnapshot.hasData) {
                      return const SizedBox.shrink();
                    }
                    final userData = userSnapshot.data!.data() ?? {};
                    final name =
                        '${userData['firstName'] ?? ''} ${userData['lastName'] ?? ''}'
                            .trim();
                    final imageUrl =
                        userData['image'] ?? 'https://via.placeholder.com/50';
                    return _buildAppointmentCard(
                      name: name.isNotEmpty ? name : 'User Name',
                      date: date,
                      status: controller.localizedStatus(status),
                      imageUrl: imageUrl,
                      appointmentId: appointmentId,
                      rawStatus: status,
                    );
                  },
                );
              },
            );
          }),
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return ListView.builder(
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
              // Reinitialize controller to restart the listener
              Get.delete<AppointmentsController>();
              Get.put(AppointmentsController(isDoctor: widget.isDoctor));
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.event_busy, size: 48, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'no_appointments'.tr,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentCard({
    required String name,
    required String date,
    required String status,
    required String imageUrl,
    required String appointmentId,
    required String? rawStatus,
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
          leading: _buildAvatar(name, imageUrl),
          title: Text(
            name,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: Color(0xFF2A2D3E),
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                '${'date'.tr}: $date',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 2),
              Text(
                '${'status'.tr}: $status',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: rawStatus == 'Accepted'
                      ? Colors.green
                      : rawStatus == 'Pending'.tr
                      ? Colors.orange
                      : Colors.red,
                ),
              ),
            ],
          ),
          trailing: widget.isDoctor
              ? _doctorActionButtons(appointmentId, rawStatus)
              : _patientCancelButton(appointmentId),
        ),
      ),
    );
  }

  Widget _buildAvatar(String name, String imageUrl) {
    return CircleAvatar(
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
    );
  }

  Widget _patientCancelButton(String appointmentId) {
    return ElevatedButton.icon(
      onPressed: () async {
        await controller.cancelAppointment(appointmentId);
        if (!controller.hasError.value) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'appointmentCancelled'.tr,
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: Colors.black87,
            ),
          );
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.redAccent,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      icon: const Icon(Icons.cancel, size: 18),
      label: Text('cancel'.tr, style: const TextStyle(fontSize: 14)),
    );
  }

  Widget _doctorActionButtons(String appointmentId, String? rawStatus) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ElevatedButton.icon(
          onPressed: rawStatus == 'Accepted'
              ? null
              : () async {
                  await controller.acceptAppointment(appointmentId);
                  if (!controller.hasError.value) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Appointment Accepted!'.tr,
                          style: const TextStyle(color: Colors.white),
                        ),
                        backgroundColor: Colors.black87,
                      ),
                    );
                  }
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          ),
          icon: const Icon(Icons.check, size: 18),
          label: Text('Accept'.tr, style: const TextStyle(fontSize: 14)),
        ),
        const SizedBox(width: 8),
        ElevatedButton.icon(
          onPressed: rawStatus == 'Rejected'
              ? null
              : () async {
                  await controller.rejectAppointment(appointmentId);
                  if (!controller.hasError.value) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Appointment Rejected!'.tr,
                          style: const TextStyle(color: Colors.white),
                        ),
                        backgroundColor: Colors.black87,
                      ),
                    );
                  }
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          ),
          icon: const Icon(Icons.close, size: 18),
          label: Text('Reject'.tr, style: const TextStyle(fontSize: 14)),
        ),
      ],
    );
  }
}
