import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/glass_card.dart';
import '../models/subject.dart';

import 'profile_screen.dart';
import 'department_screen.dart';
import 'bookmarks_screen.dart';
import 'guide_screen.dart';
import 'notification_screen.dart';
import 'calculator_screen.dart';
import 'laboratory_screen.dart';
import 'upload_notes_screen.dart';
import 'result_comparison_screen.dart';
import 'about_app_screen.dart';
import 'recent_screen.dart';
import 'vtu_results_home_screen.dart';
import 'project_dashboard_screen.dart';
import 'subject_detail_screen.dart';
import '../core/page_transition.dart';
import '../core/recent_helper.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  String? selectedScheme;
  final List<String> schemes = ['2018', '2022', '2025'];
  final User? user = FirebaseAuth.instance.currentUser;

  final List<Map<String, dynamic>> notifications = [
    {
      'title': '7th Sem Exam Update',
      'msg':
          'Finalized Time Table (2022 Scheme):\n• 31/12/2025: B**714\n• 06/01/2026: B**755/B**715\n• 10/01/2026: B**701\n• 12/01/2026: B**702\n• 14/01/2026: B**703',
      'type': 'alert',
      'color': Colors.redAccent,
      'icon': Icons.event_note_rounded,
    },
    {
      'title': 'New Notes',
      'msg': 'AI & ML Module 4 notes uploaded.',
      'type': 'update',
      'color': Colors.greenAccent,
      'icon': Icons.auto_awesome_rounded,
    },
    {
      'title': 'System Maintenance',
      'msg': 'App will be down for 2 hours tonight.',
      'type': 'info',
      'color': Colors.blueAccent,
      'icon': Icons.settings_suggest_rounded,
    },
    {
      'title': 'Holiday Alert',
      'msg': 'College closed on 1st May for Labour Day.',
      'type': 'alert',
      'color': Colors.redAccent,
      'icon': Icons.celebration_rounded,
    },
  ];

  late AnimationController _headerController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeIn,
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, -0.02), end: Offset.zero).animate(
          CurvedAnimation(parent: _headerController, curve: Curves.easeOutBack),
        );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _headerController.forward();
  }

  @override
  void dispose() {
    _headerController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned(
            top: -150,
            left: -100,
            child: _CircleBlur(
              color: Colors.greenAccent.withValues(alpha: 0.1),
              size: 400,
            ),
          ),
          Positioned(
            bottom: -100,
            right: -100,
            child: _CircleBlur(
              color: Colors.blueAccent.withValues(alpha: 0.05),
              size: 350,
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              physics:
                  const ClampingScrollPhysics(), // Fixed "page going up" by using clamping
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTopBar(), // Header back in scroll view
                            const SizedBox(height: 24),
                            _buildNotificationsSection(),
                            const SizedBox(height: 20),
                            _buildSearchBar(),
                            const SizedBox(height: 24),
                            _buildResourceHub(),
                            const SizedBox(height: 24),
                            _buildInfoCard(),
                            const SizedBox(height: 24),
                            _buildSchemeSelector(),
                            if (selectedScheme != null) ...[
                              const SizedBox(height: 24),
                              _buildChooseDepartmentSection(),
                            ],
                            const SizedBox(height: 24),
                            _buildQuickTools(),
                            const SizedBox(height: 80),
                          ],
                        ),
                      ),
                    ),
                  ),
                  _buildFooter(), // Grounded footer
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(user?.uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  final name =
                      snapshot.data?.get('name')?.toString().split(' ')[0] ??
                      'Student';
                  return Text(
                    'Hello, $name 👋',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 16,
                      letterSpacing: 1,
                    ),
                  );
                },
              ),
              const Text(
                'EngiNotes',
                style: TextStyle(
                  fontFamily: 'PlayfairDisplay',
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            FadePageRoute(page: const ProfileScreen()),
          ),
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.greenAccent.withValues(alpha: 0.5),
                width: 1.5,
              ),
            ),
            child: StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(user?.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                final photoUrl = snapshot.data?.get('photoUrl');
                return CircleAvatar(
                  radius: 22,
                  backgroundColor: const Color(0xFF1A1A1A),
                  backgroundImage:
                      (photoUrl != null && photoUrl.toString().isNotEmpty)
                      ? NetworkImage(photoUrl)
                      : null,
                  child: (photoUrl == null || photoUrl.toString().isEmpty)
                      ? const Icon(
                          Icons.person_rounded,
                          color: Colors.greenAccent,
                          size: 20,
                        )
                      : null,
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'WHAT\'S NEW',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.orangeAccent.withValues(alpha: 0.2),
                    Colors.orangeAccent.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.orangeAccent.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  ScaleTransition(
                    scale: _pulseAnimation,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Colors.orangeAccent,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.orangeAccent,
                            blurRadius: 4,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'LIVE',
                    style: TextStyle(
                      color: Colors.orangeAccent,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 155,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final item = notifications[index];
              final Color cardColor = item['color'];

              return TweenAnimationBuilder(
                duration: Duration(milliseconds: 600 + (index * 150)),
                curve: Curves.easeOutQuart,
                tween: Tween<double>(begin: 0, end: 1),
                builder: (context, double value, child) {
                  return Opacity(
                    opacity: value.clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: Offset(30 * (1 - value), 0),
                      child: Transform.scale(
                        scale: 0.95 + (0.05 * value),
                        child: child,
                      ),
                    ),
                  );
                },
                child: Container(
                  width: 300,
                  margin: const EdgeInsets.only(right: 16),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -10,
                        top: -10,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: cardColor.withValues(alpha: 0.08),
                            boxShadow: [
                              BoxShadow(
                                color: cardColor.withValues(alpha: 0.03),
                                blurRadius: 30,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                        ),
                      ),
                      GlassCard(
                        onTap: () {
                          RecentHelper.addRecent(
                            title: item['title']!,
                            subtitle: 'Notification: ${item['msg']}',
                            type: 'notification',
                            metadata: {'notification': item},
                          );

                          Navigator.push(
                            context,
                            FadePageRoute(
                              page: NotificationScreen(notification: item),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: cardColor.withValues(alpha: 0.15),
                              width: 1,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(5),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Hero(
                                      tag: 'notif_icon_${item['title']}',
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: cardColor.withValues(
                                            alpha: 0.1,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          border: Border.all(
                                            color: cardColor.withValues(
                                              alpha: 0.2,
                                            ),
                                          ),
                                        ),
                                        child: Icon(
                                          item['icon'],
                                          color: cardColor,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item['type']
                                                .toString()
                                                .toUpperCase(),
                                            style: TextStyle(
                                              color: cardColor,
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 1.2,
                                            ),
                                          ),
                                          Text(
                                            item['title']!,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              fontFamily: 'PlayfairDisplay',
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                Text(
                                  item['msg']!,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.7),
                                    fontSize: 12,
                                    height: 1.4,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'just now',
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.3,
                                        ),
                                        fontSize: 10,
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      color: cardColor.withValues(alpha: 0.4),
                                      size: 14,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return TweenAnimationBuilder<double>(
      duration: const Duration(seconds: 2),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeInOut,
      onEnd: () {},
      builder: (context, value, child) {
        return GestureDetector(
          onTap: () {
            showSearch(context: context, delegate: AppSearchDelegate());
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white.withValues(alpha: 0.08),
                  Colors.white.withValues(alpha: 0.03),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: Colors.greenAccent.withValues(
                  alpha: 0.2 + (0.1 * (1.0 - (value - 0.5).abs() * 2)),
                ),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.greenAccent.withValues(
                    alpha: 0.05 * (1.0 - (value - 0.5).abs() * 2),
                  ),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.search_rounded,
                  color: Colors.greenAccent,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Search subjects, notes...',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.3),
                      fontSize: 13,
                      letterSpacing: 0.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.greenAccent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.tune_rounded,
                    color: Colors.greenAccent,
                    size: 14,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildResourceHub() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'RESOURCE HUB',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.4),
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            _resourceCard(
              Icons.article_rounded,
              'VTU Results',
              'Check official marks.',
              Colors.redAccent,
              () {
                RecentHelper.addRecent(
                  title: 'VTU Results',
                  subtitle: 'Checked Results Portal',
                  type: 'tool',
                  metadata: {'route': 'vtu_results'},
                );
                Navigator.push(
                  context,
                  FadePageRoute(page: const VTUResultHomeScreen()),
                );
              },
            ),
            const SizedBox(width: 10),
            _resourceCard(
              Icons.science_rounded,
              'Laboratory',
              'Access all lab manuals.',
              Colors.greenAccent,
              () {
                RecentHelper.addRecent(
                  title: 'Laboratory',
                  subtitle: 'Accessed Lab Manuals',
                  type: 'tool',
                  metadata: {'route': 'laboratory'},
                );
                Navigator.push(
                  context,
                  FadePageRoute(page: const LaboratoryScreen()),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _resourceCard(
              Icons.emoji_events_rounded,
              'Battle',
              'Compare marks & roast friends.',
              Colors.orangeAccent,
              () {
                RecentHelper.addRecent(
                  title: 'Battle',
                  subtitle: 'Mark Comparison Screen',
                  type: 'tool',
                  metadata: {'route': 'battle'},
                );
                Navigator.push(
                  context,
                  FadePageRoute(page: const ResultComparisonScreen()),
                );
              },
            ),
            const SizedBox(width: 10),
            _resourceCard(
              Icons.lightbulb_rounded,
              'Projects',
              'Mini & Major Projects.',
              Colors.tealAccent,
              () {
                RecentHelper.addRecent(
                  title: 'Projects',
                  subtitle: 'Mini & Major Projects',
                  type: 'tool',
                  metadata: {'route': 'projects'},
                );
                Navigator.push(
                  context,
                  FadePageRoute(page: const ProjectDashboardScreen()),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _resourceCard(
              Icons.calculate_rounded,
              'Calculator',
              'Quick CGPA/SGPA check.',
              Colors.purpleAccent,
              () {
                RecentHelper.addRecent(
                  title: 'Calculator',
                  subtitle: 'CGPA/SGPA Calculation',
                  type: 'tool',
                  metadata: {'route': 'calculator'},
                );
                Navigator.push(
                  context,
                  FadePageRoute(page: const CalculatorScreen()),
                );
              },
            ),
            const SizedBox(width: 10),
            _resourceCard(
              Icons.upload_file_rounded,
              'Upload Notes',
              'Share study materials.',
              Colors.blueAccent,
              () {
                RecentHelper.addRecent(
                  title: 'Upload Notes',
                  subtitle: 'Contributed Study Materials',
                  type: 'tool',
                  metadata: {'route': 'upload_notes'},
                );
                Navigator.push(
                  context,
                  FadePageRoute(page: const UploadNotesScreen()),
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _resourceCard(
    IconData icon,
    String label,
    String description,
    Color color,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: GlassCard(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSchemeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CHOOSE SCHEME',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.4),
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: schemes
              .map(
                (scheme) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: scheme == schemes.last ? 0 : 12,
                    ),
                    child: _SchemeButton(
                      title: 'V-$scheme',
                      isSelected: selectedScheme == scheme,
                      onTap: () => setState(() => selectedScheme = scheme),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        if (selectedScheme == null)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Row(
                children: [
                  ScaleTransition(
                    scale: _pulseAnimation,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.orangeAccent,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.orangeAccent.withValues(alpha: 0.4),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Select a scheme to explore courses',
                    style: TextStyle(
                      color: Colors.orangeAccent,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 1,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.orangeAccent.withValues(alpha: 0.4),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildChooseDepartmentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'BROWSE CONTENT',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.4),
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 16),
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GlassCard(
            onTap: () {
              if (selectedScheme != null) {
                RecentHelper.addRecent(
                  title: 'Departments',
                  subtitle: 'Browsing V-$selectedScheme',
                  type: 'department',
                  metadata: {'scheme': selectedScheme!},
                );
                Navigator.push(
                  context,
                  FadePageRoute(
                    page: DepartmentScreen(scheme: selectedScheme!),
                  ),
                );
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  ScaleTransition(
                    scale: _pulseAnimation,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.blueAccent.withValues(alpha: 0.2),
                            Colors.blueAccent.withValues(alpha: 0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blueAccent.withValues(alpha: 0.1),
                            blurRadius: 10,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.school_outlined,
                        color: Colors.blueAccent,
                        size: 32,
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [Colors.white, Colors.white70],
                          ).createShader(bounds),
                          child: const Text(
                            'Choose Department',
                            style: TextStyle(
                              color: Colors.white,
                              fontFamily: 'PlayfairDisplay',
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Explore courses for scheme V-$selectedScheme.',
                          style: TextStyle(
                            fontFamily: 'PlayfairDisplay',
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 13,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    child: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Colors.blueAccent,
                      size: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickTools() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'QUICK TOOLS',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.4),
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 16),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _toolBtn(
                Icons.bookmark_rounded,
                'Bookmarks',
                'Saved Subjects',
                Colors.orangeAccent,
                () {
                  RecentHelper.addRecent(
                    title: 'Bookmarks',
                    subtitle: 'Saved Subjects',
                    type: 'tool',
                    metadata: {'route': 'bookmarks'},
                  );
                  Navigator.push(
                    context,
                    FadePageRoute(page: const BookmarksScreen()),
                  );
                },
              ),
              const SizedBox(width: 8),
              _toolBtn(
                Icons.history_rounded,
                'Recent',
                'Activity Feed',
                Colors.blueAccent,
                () {
                  Navigator.push(
                    context,
                    FadePageRoute(page: const RecentScreen()),
                  );
                },
              ),
              const SizedBox(width: 8),
              _toolBtn(
                Icons.info_outline_rounded,
                'About',
                'App Info',
                Colors.purpleAccent,
                () => _showAboutSheet(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _toolBtn(
    IconData icon,
    String label,
    String description,
    Color color,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: GlassCard(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.2,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                description,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 10,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAboutSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.4,
        decoration: const BoxDecoration(
          color: Color(0xFF121212),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Identity & Info',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'PlayfairDisplay',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Discover the soul behind EngiNotes.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),
              _aboutOption(
                Icons.auto_awesome_rounded,
                'About EngiNotes',
                'Learn about our mission.',
                () {
                  RecentHelper.addRecent(
                    title: 'About App',
                    subtitle: 'Mission & Vision',
                    type: 'tool',
                    metadata: {'route': 'about'},
                  );
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    FadePageRoute(page: const AboutAppScreen()),
                  );
                },
              ),
              const SizedBox(height: 12),
              _aboutOption(
                Icons.menu_book_rounded,
                'App Guide',
                'Learn how to use EngiNotes.',
                () {
                  RecentHelper.addRecent(
                    title: 'App Guide',
                    subtitle: 'Usage Tutorial',
                    type: 'tool',
                    metadata: {'route': 'guide'},
                  );
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    FadePageRoute(page: const GuideScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _aboutOption(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return GlassCard(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icon, color: Colors.purpleAccent, size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.greenAccent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: Colors.greenAccent,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Smart Learning',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Access all engineering notes, organized by schemes.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black,
            Color(0xFF1A120B), // Deep brown
          ],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 40),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Background Watermark Text - Properly centered and elegant
          Opacity(
            opacity: 0.05,
            child: Text(
              'ENGINOTES',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 12,
              ),
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 80),

              // Bottom horizon arc and copyright
              Center(
                child: Column(
                  children: [
                    // Horizon Arc Glow effect
                    Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Container(
                          width: double.infinity,
                          height: 40,
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFFCD7F32,
                                ).withValues(alpha: 0.15),
                                blurRadius: 70,
                                spreadRadius: 10,
                                offset: const Offset(0, 30),
                              ),
                            ],
                          ),
                        ),
                        CustomPaint(
                          size: const Size(double.infinity, 10),
                          painter: HorizonArcPainter(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      '© 2025 EngiNotes. All rights reserved.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.2),
                        fontSize: 10,
                        letterSpacing: 0.5,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class HorizonArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          const Color(0xFFCD7F32).withValues(alpha: 0.4), // Muted copper
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path()
      ..moveTo(0, size.height)
      ..quadraticBezierTo(
        size.width / 2,
        -size.height,
        size.width,
        size.height,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SchemeButton extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _SchemeButton({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.greenAccent
              : Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? Colors.greenAccent
                : Colors.white.withValues(alpha: 0.1),
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: isSelected
                  ? Colors.black
                  : Colors.white.withValues(alpha: 0.6),
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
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
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: Center(
        child: Container(
          width: size * 0.8,
          height: size * 0.8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: color, blurRadius: 100, spreadRadius: 50),
            ],
          ),
        ),
      ),
    );
  }
}

class AppSearchDelegate extends SearchDelegate {
  final List<String> subjects = [
    'Mathematics-I',
    'Mathematics-II',
    'Applied Physics',
    'Applied Chemistry',
    'C Programming',
    'Data Structures',
    'Design & Analysis of Algorithms',
    'Microcontrollers',
    'Operating Systems',
    'Computer Networks',
    'Software Engineering',
    'Artificial Intelligence',
    'Machine Learning',
    'Cloud Computing',
    'Internet of Things (IoT)',
    'Cyber Security',
    'Big Data Analytics',
    'Natural Language Processing',
    'Computer Vision',
    'Deep Learning',
  ];

  @override
  ThemeData appBarTheme(BuildContext context) {
    return ThemeData(
      scaffoldBackgroundColor: Colors.black,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none,
        hintStyle: TextStyle(color: Colors.white24),
      ),
      textTheme: const TextTheme(titleLarge: TextStyle(color: Colors.white)),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear_rounded, color: Colors.greenAccent),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = subjects
        .where((s) => s.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return Container(
      color: Colors.black,
      child: ListView.builder(
        itemCount: results.length,
        itemBuilder: (context, index) {
          return _searchResultItem(context, results[index]);
        },
      ),
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = subjects
        .where((s) => s.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return Container(
      color: Colors.black,
      child: ListView.builder(
        itemCount: suggestions.length,
        itemBuilder: (context, index) {
          return _searchResultItem(context, suggestions[index]);
        },
      ),
    );
  }

  Widget _searchResultItem(BuildContext context, String title) {
    return ListTile(
      onTap: () {
        close(context, null);
        Navigator.push(
          context,
          FadePageRoute(
            page: SubjectDetailScreen(
              subject: Subject(
                name: title,
                code: 'SCH-${title.substring(0, 3).toUpperCase()}',
                difficulty: 'Intermediate',
                scheme: '2022',
              ),
            ),
          ),
        );
      },
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.greenAccent.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.menu_book_rounded,
          color: Colors.greenAccent,
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        'Study materials & notes',
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.4),
          fontSize: 12,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        color: Colors.white24,
        size: 12,
      ),
    );
  }
}
