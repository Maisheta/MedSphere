import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../auth/register.dart';

class OnBoarding extends StatefulWidget {
  const OnBoarding({super.key});

  @override
  State<OnBoarding> createState() => _OnBoardingState();
}

class _OnBoardingState extends State<OnBoarding> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<Map<String, String>> onboardingData = [
    {
      "image": "assets/s1.jpg",
      "title": "Welcome to MedSphere".tr,
      "subtitle":
          "Find the best doctors near you,Get instant access to trusted doctors across various specialties"
              .tr,
    },
    {
      "image": "assets/s2.jpg",
      "title": " Book your appointment".tr,
      "subtitle":
          "Book your appointment in seconds,Choose your doctor, pick your time, and book instantly from your phone."
              .tr,
    },
    {
      "image": "assets/s3.jpg",
      "title": "medical visit history".tr,
      "subtitle":
          "Reminders and medical visit history,Track your appointments and visit history with ease."
              .tr,
    },
  ];

  void _nextPage() {
    if (_currentIndex < onboardingData.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );
    } else {
      GetStorage().write('seenOnBoarding', true);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => RegisterScreen()),
      );
    }
  }

  Widget _buildDot(int index) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      width: _currentIndex == index ? 12 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: _currentIndex == index
            ? Color(0xFF535DC0)
            : Colors.grey.shade400,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: PageView.builder(
        controller: _pageController,
        itemCount: onboardingData.length,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        itemBuilder: (context, index) {
          final data = onboardingData[index];
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                data["image"]!,
                width: 500,
                height: 300,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  data["title"]!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF535DC0),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  data["subtitle"]!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  onboardingData.length,
                  (index) => _buildDot(index),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(left: 40, right: 40, bottom: 50),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: () {
                GetStorage().write('seenOnBoarding', true);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => RegisterScreen()),
                );
              },
              child: Text(
                'Skip'.tr,
                style: TextStyle(color: Color(0xFF535DC0), fontSize: 16),
              ),
            ),
            GestureDetector(
              onTap: _nextPage,
              child: Text(
                _currentIndex == onboardingData.length - 1
                    ? "Start".tr
                    : "Next".tr,
                style: TextStyle(color: Color(0xFF535DC0), fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
