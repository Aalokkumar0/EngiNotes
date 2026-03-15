import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../widgets/department_card.dart';
import '../screens/semester_screen.dart';
import '../screens/profile_screen.dart';
import '../core/page_transition.dart';

class DepartmentScreen extends StatefulWidget {
  final String scheme;

  const DepartmentScreen({super.key, required this.scheme});

  @override
  State<DepartmentScreen> createState() => _DepartmentScreenState();
}

class _DepartmentScreenState extends State<DepartmentScreen> {
  bool _isInitializing = true;

  final List<Map<String, String>> departments = const [
    {
      'title': 'Computer Science',
      'desc': 'Logic, coding, and the future of tech.',
    },
    {
      'title': 'Information Science',
      'desc': 'Data systems and information management.',
    },
    {
      'title': 'AI & Machine Learning',
      'desc': 'Smart algorithms and neural networks.',
    },
    {'title': 'Electronics', 'desc': 'Circuits, chips, and hardware design.'},
    {'title': 'Electrical', 'desc': 'Power systems and energy engineering.'},
    {'title': 'Mechanical', 'desc': 'Machines, thermodynamics, and design.'},
    {
      'title': 'Civil Engineering',
      'desc': 'Infrastructure, buildings, and structures.',
    },
  ];

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _isInitializing = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          RepaintBoundary(
            child: Stack(
              children: [
                Positioned(
                  top: -100,
                  left: -50,
                  child: _CircleBlur(
                    color: Colors.greenAccent.withValues(alpha: 0.1),
                    size: 300,
                  ),
                ),
                Positioned(
                  bottom: 50,
                  right: -50,
                  child: _CircleBlur(
                    color: Colors.blueAccent.withValues(alpha: 0.05),
                    size: 250,
                  ),
                ),
              ],
            ),
          ),

          SafeArea(
            child: _isInitializing
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Colors.greenAccent,
                      strokeWidth: 2,
                    ),
                  )
                : CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      SliverAppBar(
                        expandedHeight: 180,
                        pinned: true,
                        stretch: true,
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        leading: IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        flexibleSpace: FlexibleSpaceBar(
                          centerTitle: true,
                          title: ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 45),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'Departments',
                                  style: TextStyle(
                                    fontFamily: 'PlayfairDisplay',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  'V-${widget.scheme}',
                                  style: TextStyle(
                                    fontSize: 8,
                                    color: Colors.greenAccent.withValues(
                                      alpha: 0.7,
                                    ),
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          background: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.greenAccent.withValues(alpha: 0.2),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.auto_stories_rounded,
                                size: 80,
                                color: Colors.white10,
                              ),
                            ],
                          ),
                        ),
                        actions: [
                          IconButton(
                            icon: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.greenAccent.withValues(
                                    alpha: 0.5,
                                  ),
                                ),
                              ),
                              child: const Icon(
                                Icons.person_rounded,
                                color: Colors.greenAccent,
                                size: 20,
                              ),
                            ),
                            onPressed: () => Navigator.push(
                              context,
                              FadePageRoute(page: const ProfileScreen()),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
                        sliver: AnimationLimiter(
                          child: SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 20,
                                  crossAxisSpacing: 20,
                                  childAspectRatio: 0.75,
                                ),
                            delegate: SliverChildBuilderDelegate((
                              context,
                              index,
                            ) {
                              return AnimationConfiguration.staggeredGrid(
                                position: index,
                                duration: const Duration(milliseconds: 500),
                                columnCount: 2,
                                child: ScaleAnimation(
                                  child: FadeInAnimation(
                                    child: DepartmentCard(
                                      title: departments[index]['title']!,
                                      description: departments[index]['desc']!,
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          FadePageRoute(
                                            page: SemesterScreen(
                                              department:
                                                  departments[index]['title']!,
                                              scheme: widget.scheme,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              );
                            }, childCount: departments.length),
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
