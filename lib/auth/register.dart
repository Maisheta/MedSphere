import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Controller/register_controller.dart';
import 'login.dart';

class RegisterScreen extends StatelessWidget {
  RegisterScreen({super.key});

  final controller = Get.put(RegisterController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Form(
            key: controller.formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 50),
                const SizedBox(height: 30),
                Text(
                  'Create Account'.tr,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF535DC0),
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: controller.firstNameController,
                  decoration: InputDecoration(
                    labelText: 'First Name'.tr,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter your first name'.tr : null,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: controller.lastNameController,
                  decoration: InputDecoration(
                    labelText: 'Last Name'.tr,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter your last name'.tr : null,
                ),
                const SizedBox(height: 25),
                TextFormField(
                  controller: controller.emailController,
                  decoration: InputDecoration(
                    labelText: 'Email'.tr,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value!.isEmpty) return 'Please enter your email'.tr;
                    if (!RegExp(
                      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                    ).hasMatch(value)) {
                      return 'Please enter a valid email'.tr;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: controller.passwordController,
                  decoration: InputDecoration(
                    labelText: 'Password'.tr,
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter your password'.tr;
                    }
                    if (value.length < 8) {
                      return 'Password must be at least 8 characters'.tr;
                    }
                    return null;
                  },
                ),
                Obx(
                  () => Row(
                    children: [
                      Radio<String>(
                        value: 'patient',
                        groupValue: controller.selectedRole.value,
                        onChanged: (value) =>
                            controller.selectedRole.value = value,
                      ),
                      Text('Patient'.tr),
                      Radio<String>(
                        value: 'doctor',
                        groupValue: controller.selectedRole.value,
                        onChanged: (value) =>
                            controller.selectedRole.value = value,
                      ),
                      Text('Doctor'.tr),
                    ],
                  ),
                ),
                Obx(() {
                  if (controller.selectedRole.value == 'doctor') {
                    return Column(
                      children: [
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: controller.specialtyController,
                          decoration: InputDecoration(
                            labelText: 'Specialty'.tr,
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please enter your specialty'.tr;
                            }
                            return null;
                          },
                        ),
                      ],
                    );
                  } else if (controller.selectedRole.value == 'patient') {
                    return Column(
                      children: [
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: controller.medicalHistoryController,
                          decoration: InputDecoration(
                            labelText: 'Medical History'.tr,
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please enter your medical history'.tr;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: controller.medicationsController,
                          decoration: InputDecoration(
                            labelText: 'Medications'.tr,
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please enter your medications'.tr;
                            }
                            return null;
                          },
                        ),
                      ],
                    );
                  }
                  return SizedBox.shrink();
                }),
                const SizedBox(height: 30),
                Obx(
                  () => ElevatedButton(
                    onPressed: controller.isLoading.value
                        ? null
                        : controller.register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF535DC0),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 50,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: controller.isLoading.value
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Create Account'.tr,
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                  ),
                ),
                const SizedBox(height: 20),
                TextButton(
                  onPressed: () {
                    Get.offAll(() => LoginScreen());
                  },
                  child: Text(
                    'Already have an account? Login'.tr,
                    style: TextStyle(color: Color(0xFF535DC0)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
