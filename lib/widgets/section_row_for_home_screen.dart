import 'package:flutter/material.dart';
import 'package:omni_play_app/widgets/media_card_for_home_screen.dart';
import '../models/media_item.dart';

// ── Section Row ──────────────────────────────────────────────────────────────
// -- HOME SCREEN --------------------------------------------------------------

class SectionRow extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<MediaItem> items;

  const SectionRow({
    required this.title,
    required this.icon,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Text("No items found", style: TextStyle(color: Colors.white38)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFFE50914)),
              const SizedBox(width: 8),
              Text(title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            itemBuilder: (context, index) => MediaCard(item: items[index]),
          ),
        ),
      ],
    );
  }
}