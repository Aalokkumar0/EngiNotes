import 'package:flutter/material.dart';
import '../core/recent_helper.dart';
import '../widgets/glass_card.dart';
import '../models/subject.dart';
import '../core/pdf_helper.dart';
import '../core/page_transition.dart';
import 'subject_detail_screen.dart';
import 'pdf_viewer_screen.dart';
import 'notification_screen.dart';
import 'laboratory_screen.dart';
import 'result_comparison_screen.dart';
import 'upload_notes_screen.dart';
import 'calculator_screen.dart';
import 'bookmarks_screen.dart';
import 'about_app_screen.dart';
import 'guide_screen.dart';
import 'department_screen.dart';
import 'vtu_result_web_view_page.dart';

class RecentScreen extends StatefulWidget {
  const RecentScreen({super.key});

  @override
  State<RecentScreen> createState() => _RecentScreenState();
}

class _RecentScreenState extends State<RecentScreen> {
  List<RecentItem> recentItems = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadRecent();
  }

  Future<void> loadRecent() async {
    final items = await RecentHelper.getRecent();
    if (mounted) {
      setState(() {
        recentItems = items;
        isLoading = false;
      });
    }
  }

  String _formatDateTime(DateTime dt) {
    final date = "${dt.day}/${dt.month}/${dt.year}";
    int hour = dt.hour;
    final period = hour >= 12 ? "PM" : "AM";
    hour = hour % 12;
    hour = hour == 0 ? 12 : hour;
    final time = "${hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} $period";
    return "$date • $time";
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'subject': return Icons.auto_stories_rounded;
      case 'department': return Icons.school_rounded;
      case 'semester': return Icons.grid_view_rounded;
      case 'pdf': return Icons.picture_as_pdf_rounded;
      case 'tool': return Icons.construction_rounded;
      case 'notification': return Icons.notifications_active_rounded;
      case 'result': return Icons.assignment_turned_in_rounded;
      default: return Icons.history_rounded;
    }
  }

  Color _getColorForType(String type) {
    switch (type) {
      case 'subject': return Colors.greenAccent;
      case 'department': return Colors.blueAccent;
      case 'semester': return Colors.purpleAccent;
      case 'pdf': return Colors.redAccent;
      case 'tool': return Colors.orangeAccent;
      case 'notification': return Colors.yellowAccent;
      case 'result': return Colors.cyanAccent;
      default: return Colors.white;
    }
  }

  void _handleItemTap(RecentItem item) async {
    switch (item.type) {
      case 'result':
        Navigator.push(context, FadePageRoute(page: const VTUResultWebViewPage()));
        break;
        
      case 'subject':
        final metadata = item.metadata;
        if (metadata != null) {
          final subject = Subject(
            name: metadata['name'] ?? item.title,
            code: metadata['code'] ?? '',
            difficulty: metadata['difficulty'] ?? '',
            department: metadata['department'] ?? '',
            semester: metadata['semester'] ?? 0,
            scheme: metadata['scheme'] ?? '',
          );
          Navigator.push(context, FadePageRoute(page: SubjectDetailScreen(subject: subject)));
        }
        break;

      case 'pdf':
        final metadata = item.metadata;
        if (metadata != null) {
          final assetPath = metadata['assetPath'];
          final title = metadata['title'] ?? item.title;
          if (assetPath != null) {
            final path = await PdfHelper.loadAsset(assetPath);
            if (!mounted) return;
            Navigator.push(context, FadePageRoute(page: PdfViewerScreen(title: title, path: path, isFirebase: false)));
          }
        }
        break;

      case 'notification':
        final metadata = item.metadata;
        if (metadata != null) {
          final notif = metadata['notification'];
          if (notif != null) {
            Navigator.push(context, FadePageRoute(page: NotificationScreen(notification: Map<String, dynamic>.from(notif))));
          }
        }
        break;

      case 'tool':
        final metadata = item.metadata;
        if (metadata != null) {
          final route = metadata['route'];
          Widget? target;
          switch (route) {
            case 'laboratory': target = const LaboratoryScreen(); break;
            case 'battle': target = const ResultComparisonScreen(); break;
            case 'upload_notes': target = const UploadNotesScreen(); break;
            case 'calculator': target = const CalculatorScreen(); break;
            case 'bookmarks': target = const BookmarksScreen(); break;
            case 'about': target = const AboutAppScreen(); break;
            case 'guide': target = const GuideScreen(); break;
          }
          if (target != null) {
            Navigator.push(context, FadePageRoute(page: target));
          }
        }
        break;

      case 'department':
        final metadata = item.metadata;
        if (metadata != null) {
          final scheme = metadata['scheme'];
          if (scheme != null) {
            Navigator.push(context, FadePageRoute(page: DepartmentScreen(scheme: scheme)));
          }
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned(top: -100, right: -50, child: _CircleBlur(color: Colors.blueAccent.withValues(alpha: 0.1), size: 300)),
          
          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverAppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                  actions: [
                    if (recentItems.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.delete_sweep_rounded, color: Colors.redAccent),
                        onPressed: () async {
                          await RecentHelper.clearAll();
                          loadRecent();
                        },
                      ),
                  ],
                  expandedHeight: 80,
                  floating: true,
                  flexibleSpace: const FlexibleSpaceBar(
                    centerTitle: true,
                    title: Text('Activity History', 
                      style: TextStyle(fontFamily: 'PlayfairDisplay', fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20)),
                  ),
                ),
                if (isLoading)
                  const SliverFillRemaining(child: Center(child: CircularProgressIndicator(color: Colors.blueAccent)))
                else if (recentItems.isEmpty)
                  SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.history_rounded, size: 64, color: Colors.white.withValues(alpha: 0.1)),
                          const SizedBox(height: 16),
                          const Text('No activity recorded yet', style: TextStyle(color: Colors.blueAccent, fontSize: 16)),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final item = recentItems[index];
                          final color = _getColorForType(item.type);
                          
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Dismissible(
                              key: Key('${item.timestamp.toIso8601String()}_${item.title}'),
                              direction: DismissDirection.startToEnd,
                              onDismissed: (direction) async {
                                await RecentHelper.removeRecent(item);
                                setState(() {
                                  recentItems.removeAt(index);
                                });
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('${item.title} removed from history'),
                                    backgroundColor: Colors.grey[900],
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              },
                              background: Container(
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.only(left: 20),
                                decoration: BoxDecoration(
                                  color: Colors.redAccent.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                              ),
                              child: GlassCard(
                                onTap: () => _handleItemTap(item),
                                child: ListTile(
                                  leading: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: color.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(_getIconForType(item.type), color: color, size: 20),
                                  ),
                                  title: Text(item.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.subtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12)),
                                      const SizedBox(height: 4),
                                      Text(
                                        _formatDateTime(item.timestamp),
                                        style: TextStyle(color: color.withValues(alpha: 0.4), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
                                      ),
                                    ],
                                  ),
                                  trailing: Icon(Icons.chevron_right_rounded, color: Colors.white.withValues(alpha: 0.2)),
                                ),
                              ),
                            ),
                          );
                        },
                        childCount: recentItems.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleBlur extends StatelessWidget {
  final Color color;
  final double size;
  const _CircleBlur({required this.color, required this.size});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: Center(child: Container(width: size * 0.8, height: size * 0.8, decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: color, blurRadius: 100, spreadRadius: 50)]))),
    );
  }
}
