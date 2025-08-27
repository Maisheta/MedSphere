import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:medsphere/screens/appointments_screen.dart';
import '../screens/profile_screen.dart';
import 'home_screen.dart';

class MainNavigation extends StatefulWidget {
  final bool isDoctor;

  const MainNavigation({super.key, required this.isDoctor});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(isDoctor: widget.isDoctor),
      AppointmentsScreen(isDoctor: widget.isDoctor),
      ProfileScreen(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'.tr),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Appointments'.tr,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile'.tr,
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFF535DC0),
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
