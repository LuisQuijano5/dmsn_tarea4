import 'package:flutter/material.dart';
import 'package:tarea4/ui/screens/calendar_screen.dart';
import 'package:tarea4/ui/screens/catalog_screen.dart';
import 'package:tarea4/ui/screens/clients_screen.dart';
import 'package:tarea4/ui/screens/dashboard_screen.dart';
import 'package:tarea4/ui/shared/bottom_nav.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // The list of pages your BottomNav switches between
  final List<Widget> _pages = [
    const DashboardScreen(),
    const CatalogScreen(),
    const CalendarScreen(),
    const ClientsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNav(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        }),
    );
  }
}