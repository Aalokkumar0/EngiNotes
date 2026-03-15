import 'package:flutter/material.dart';
import '../widgets/glass_card.dart';

class ProjectDashboardScreen extends StatefulWidget {
  const ProjectDashboardScreen({super.key});

  @override
  State<ProjectDashboardScreen> createState() => _ProjectDashboardScreenState();
}

class _ProjectDashboardScreenState extends State<ProjectDashboardScreen> with TickerProviderStateMixin {
  late AnimationController _mainController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final List<Map<String, dynamic>> miniProjects = [
    {
      'title': 'Smart Home Automation',
      'domain': 'IoT',
      'level': 'Beginner',
      'color': Colors.blueAccent,
      'icon': Icons.home_rounded,
    },
    {
      'title': 'Attendance System',
      'domain': 'Web/App',
      'level': 'Intermediate',
      'color': Colors.greenAccent,
      'icon': Icons.person_search_rounded,
    },
    {
      'title': 'Simple Weather App',
      'domain': 'Mobile',
      'level': 'Beginner',
      'color': Colors.orangeAccent,
      'icon': Icons.wb_sunny_rounded,
    },
  ];

  final List<Map<String, dynamic>> majorProjects = [
    {
      'title': 'Self-Driving Drone',
      'domain': 'Robotics/AI',
      'level': 'Advanced',
      'color': Colors.purpleAccent,
      'icon': Icons.airplanemode_active_rounded,
    },
    {
      'title': 'Blockchain Voting',
      'domain': 'Cyber Security',
      'level': 'Hard',
      'color': Colors.redAccent,
      'icon': Icons.lock_rounded,
    },
    {
      'title': 'E-Commerce Platform',
      'domain': 'Full Stack',
      'level': 'Advanced',
      'color': Colors.tealAccent,
      'icon': Icons.shopping_cart_rounded,
    },
  ];

  @override
  void initState() {
    super.initState();
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeAnimation = CurvedAnimation(parent: _mainController, curve: Curves.easeIn);
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero)
        .animate(CurvedAnimation(parent: _mainController, curve: Curves.easeOutQuart));

    _mainController.forward();
  }

  @override
  void dispose() {
    _mainController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Dynamic Background Blurs
          _AnimatedBlur(color: Colors.blueAccent.withValues(alpha: 0.1), top: -80, right: -80, size: 300),
          _AnimatedBlur(color: Colors.purpleAccent.withValues(alpha: 0.05), bottom: -50, left: -50, size: 250),
          
          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _buildHeader()),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _sectionTitle('MINI PROJECTS', Icons.bolt_rounded, Colors.orangeAccent),
                      const SizedBox(height: 12),
                      _buildProjectList(miniProjects),
                      const SizedBox(height: 30),
                      _sectionTitle('MAJOR PROJECTS', Icons.rocket_launch_rounded, Colors.purpleAccent),
                      const SizedBox(height: 12),
                      _buildProjectList(majorProjects),
                      const SizedBox(height: 40),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 24, 12),
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                padding: EdgeInsets.zero,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Project Hub', 
                      style: TextStyle(
                        fontFamily: 'PlayfairDisplay', 
                        fontSize: 24, 
                        fontWeight: FontWeight.bold, 
                        color: Colors.white,
                        letterSpacing: 0.5
                      )
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 1.5,
                          decoration: BoxDecoration(
                            color: Colors.greenAccent,
                            borderRadius: BorderRadius.circular(1),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'INNOVATE • BUILD • DEPLOY', 
                            style: TextStyle(
                              color: Colors.white38, 
                              fontSize: 9, 
                              fontWeight: FontWeight.bold, 
                              letterSpacing: 1.2
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 10),
          Text(
            title, 
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.4), 
              fontSize: 10, 
              fontWeight: FontWeight.bold, 
              letterSpacing: 2
            )
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 0.5,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.white.withValues(alpha: 0.1), Colors.transparent],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectList(List<Map<String, dynamic>> projects) {
    return Column(
      children: List.generate(projects.length, (index) {
        final project = projects[index];
        final Color color = project['color'];
        
        return TweenAnimationBuilder<double>(
          duration: Duration(milliseconds: 600 + (index * 150)),
          curve: Curves.easeOutQuart,
          tween: Tween(begin: 0.0, end: 1.0),
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(20 * (1 - value), 0),
                child: child,
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GlassCard(
              onTap: () {},
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [color.withValues(alpha: 0.15), color.withValues(alpha: 0.02)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: color.withValues(alpha: 0.1), width: 0.5),
                      ),
                      child: Icon(project['icon'], color: color, size: 20),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            project['title'], 
                            style: const TextStyle(
                              color: Colors.white, 
                              fontWeight: FontWeight.bold, 
                              fontSize: 15,
                              letterSpacing: 0.3
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Flexible(child: _buildBadge(project['domain'], Colors.white.withValues(alpha: 0.04), Colors.white60)),
                              const SizedBox(width: 6),
                              Flexible(child: _buildBadge(project['level'], color.withValues(alpha: 0.08), color)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.arrow_forward_ios_rounded, color: Colors.white.withValues(alpha: 0.1), size: 12),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildBadge(String text, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05), width: 0.5),
      ),
      child: Text(
        text, 
        style: TextStyle(color: textColor, fontSize: 8.5, fontWeight: FontWeight.w600),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _AnimatedBlur extends StatefulWidget {
  final Color color;
  final double size;
  final double? top, bottom, left, right;

  const _AnimatedBlur({required this.color, required this.size, this.top, this.bottom, this.left, this.right});

  @override
  State<_AnimatedBlur> createState() => _AnimatedBlurState();
}

class _AnimatedBlurState extends State<_AnimatedBlur> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat(reverse: true);
    _animation = Tween<double>(begin: 1.0, end: 1.15).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: widget.top, bottom: widget.bottom, left: widget.left, right: widget.right,
      child: ScaleTransition(
        scale: _animation,
        child: Container(
          width: widget.size, height: widget.size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color),
          child: Center(
            child: Container(
              width: widget.size * 0.7, height: widget.size * 0.7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: widget.color, blurRadius: 80, spreadRadius: 40)],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
