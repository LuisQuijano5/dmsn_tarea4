import 'package:flutter/material.dart';

class BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap; 

  const BottomNav({
    super.key, 
    required this.currentIndex, 
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      height: 65,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildNavItem(context, Icons.home_rounded, 0),
          _buildNavItem(context, Icons.grid_view_rounded, 1),
          _buildNavItem(context, Icons.calendar_today_rounded, 2),
          _buildNavItem(context, Icons.people_rounded, 3)
        ],
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, IconData icon, int index) {
    final colorScheme = Theme.of(context).colorScheme;
    final bool isActive = currentIndex == index;

    return IconButton(
      icon: Icon(
        icon,
        color: isActive ? colorScheme.primary : colorScheme.onSurface.withOpacity(0.4),
        size: isActive ? 28 : 24,
      ),
      onPressed: () => onTap(index), 
    );
  }
}