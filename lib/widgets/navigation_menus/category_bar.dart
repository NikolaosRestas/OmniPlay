import 'package:flutter/material.dart';

class CategoryBar extends StatelessWidget {
  final int selectedCategory;
  final Function(int) onTap;

  const CategoryBar({
    super.key,
    required this.selectedCategory,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final List<String> categories = [
      "Movies",
      "Games",
      "Books"
    ];

    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final isSelected = index == selectedCategory;

          return GestureDetector(
            onTap: () => onTap(index),
            child: Padding(
              padding: const EdgeInsets.only(right: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.grey,
                      fontSize: 16,
                      fontWeight:
                      isSelected ? FontWeight.bold : FontWeight.w500,
                    ),
                    child: Text(categories[index]),
                  ),

                  const SizedBox(height: 6),

                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    height: 3,
                    width: isSelected ? 26 : 0,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A84FF), // 🔵 PlayStation blue
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}