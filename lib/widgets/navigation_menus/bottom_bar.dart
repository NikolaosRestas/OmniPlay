import 'package:flutter/material.dart';

class BottomBar extends StatelessWidget {
  final int selectedScreen;
  final Function(int) onTap;

  const BottomBar({
    super.key,
    required this.selectedScreen,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      decoration: const BoxDecoration(
        color: Color(0xFF121212), // Netflix dark
        boxShadow: [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          barItem(Icons.home, 'Home', 0),
          barItem(Icons.favorite, 'Favorites', 1),
          barItem(Icons.message, 'Community', 2),
        ],
      ),
    );
  }

  Widget barItem(IconData icon, String text, int i) {
    final bool active = selectedScreen == i;

    return GestureDetector(
      onTap: () => onTap(i),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 26,
            color: active
                ? const Color(0xFFE50914) // Netflix red
                : Colors.grey,
          ),
          const SizedBox(height: 4),
          Text(
            text,
            style: TextStyle(
              color: active
                  ? const Color(0xFFE50914)
                  : Colors.grey,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}