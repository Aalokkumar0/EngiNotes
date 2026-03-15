import 'package:flutter/material.dart';
import 'glass_card.dart';

class DepartmentCard extends StatelessWidget {
  final String title;
  final String description; // Added description
  final VoidCallback onTap;

  const DepartmentCard({
    super.key,
    required this.title,
    required this.description, // Added description
    required this.onTap,
  });

  IconData _getIcon() {
    final lowerTitle = title.toLowerCase();
    if (lowerTitle.contains('computer') || lowerTitle.contains('cs') || lowerTitle.contains('ise') || lowerTitle.contains('ai')) {
      return Icons.code_rounded;
    } else if (lowerTitle.contains('mech')) {
      return Icons.settings_suggest_rounded;
    } else if (lowerTitle.contains('electrical') || lowerTitle.contains('eee')) {
      return Icons.bolt_rounded;
    } else if (lowerTitle.contains('civil')) {
      return Icons.architecture_rounded;
    } else if (lowerTitle.contains('electronic') || lowerTitle.contains('ece')) {
      return Icons.memory_rounded;
    }
    return Icons.school_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 600),
      tween: Tween<double>(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: GlassCard(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min, // Ensure it doesn't try to take extra space
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.greenAccent.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getIcon(),
                  size: 24,
                  color: Colors.greenAccent,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontFamily: 'PlayfairDisplay',
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description, // Display the department-specific content
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.white.withValues(alpha: 0.4),
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.greenAccent.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Explore',
                  style: TextStyle(
                    fontSize: 9,
                    color: Colors.greenAccent,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
