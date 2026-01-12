import 'package:flutter/material.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';

import 'task_screen.dart';
import 'calendar_screen.dart';
import 'profile_screen.dart';

class NavbarScreen extends StatefulWidget {
  const NavbarScreen({super.key});

  @override
  State<NavbarScreen> createState() => _NavbarScreenState();
}

class _NavbarScreenState extends State<NavbarScreen> {
  int _index = 0;

  final List<Widget> _pages = [TaskScreen(), CalendarScreen(), ProfileScreen()];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Scaffold(
      body: _pages[_index],

      bottomNavigationBar: CurvedNavigationBar(
        index: _index,
        height: 64,
        backgroundColor: Colors.transparent,
        color: primary,
        buttonBackgroundColor: primary,
        animationDuration: const Duration(milliseconds: 300),

        items: const [
          CurvedNavigationBarItem(
            child: Icon(Icons.checklist, color: Colors.white),
            label: 'Tugas',
            labelStyle: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          CurvedNavigationBarItem(
            child: Icon(Icons.calendar_month, color: Colors.white),
            label: 'Kalender',
            labelStyle: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          CurvedNavigationBarItem(
            child: Icon(Icons.person, color: Colors.white),
            label: 'Profil',
            labelStyle: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],

        onTap: (index) {
          setState(() {
            _index = index;
          });
        },
      ),
    );
  }
}
