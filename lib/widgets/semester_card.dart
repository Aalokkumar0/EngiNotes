import 'package:flutter/material.dart';
import '../core/page_transition.dart';
import '../screens/subject_screen.dart';
import 'glass_card.dart';

class SemesterCard extends StatelessWidget {
  final int semester;
  final String department;
  final String scheme;

  const SemesterCard({
    super.key,
    required this.semester,
    required this.department,
    required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      duration: const Duration(milliseconds: 500),
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.scale(
            scale: 0.8 + (0.2 * value),
            child: child,
          ),
        );
      },
      child: GlassCard(
        onTap: () {
          Navigator.push(
            context,
            FadePageRoute(
              page: SubjectScreen(
                department: department,
                semester: semester,
                scheme: scheme,
              ),
            ),
          );
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'SEM',
              style: TextStyle(
                fontSize: 14,
                color: Colors.greenAccent.withValues(alpha: 0.7),
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            Text(
              '$semester',
              style: const TextStyle(
                fontSize: 48,
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
            Container(
              height: 4,
              width: 30,
              decoration: BoxDecoration(
                color: Colors.greenAccent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
