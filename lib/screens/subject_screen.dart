import 'package:flutter/material.dart';
import '../models/subject.dart';
import '../widgets/subject_tile.dart';
import '../widgets/glass_card.dart';
import '../core/json_helper.dart';
import '../core/page_transition.dart';
import 'bookmarks_screen.dart';

class SubjectScreen extends StatefulWidget {
  final String department;
  final int semester;
  final String scheme;

  const SubjectScreen({
    super.key,
    required this.department,
    required this.semester,
    required this.scheme,
  });

  @override
  State<SubjectScreen> createState() => _SubjectScreenState();
}

class _SubjectScreenState extends State<SubjectScreen> with TickerProviderStateMixin {
  List<Subject> subjects = [];
  List<Subject> filteredSubjects = [];
  bool isLoading = true;
  late AnimationController _headerController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(parent: _headerController, curve: Curves.easeIn);
    loadSubjects();
    _headerController.forward();
  }

  @override
  void dispose() {
    _headerController.dispose();
    super.dispose();
  }

  Future<void> loadSubjects() async {
    List<Subject> loadedSubjects = await JsonHelper.loadSubjects(
      department: widget.department,
      semester: widget.semester,
      scheme: widget.scheme,
    );
    
    subjects = loadedSubjects;
    filteredSubjects = subjects;
    setState(() => isLoading = false);
  }

  void search(String query) {
    setState(() {
      filteredSubjects = subjects.where((s) {
        return s.name.toLowerCase().contains(query.toLowerCase()) ||
            s.code.toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned(top: -100, right: -50, child: _CircleBlur(color: Colors.greenAccent.withValues(alpha: 0.1), size: 300)),
          Positioned(bottom: -50, left: -50, child: _CircleBlur(color: Colors.blueAccent.withValues(alpha: 0.05), size: 250)),
          
          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildAppBar(),
                _buildSearchField(),
                if (isLoading)
                  const SliverFillRemaining(child: Center(child: CircularProgressIndicator(color: Colors.greenAccent)))
                else if (filteredSubjects.isEmpty)
                  SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off_rounded, size: 64, color: Colors.white.withValues(alpha: 0.1)),
                          const SizedBox(height: 16),
                          Text(
                            'No subjects found for V-${widget.scheme}', 
                            style: const TextStyle(color: Colors.grey, fontSize: 16)
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Try selecting a different scheme or semester.', 
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 12)
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  _buildSubjectList(),
                const SliverToBoxAdapter(child: SizedBox(height: 40)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverToBoxAdapter(
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
          child: Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 22),
                padding: EdgeInsets.zero,
                alignment: Alignment.centerLeft,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.department,
                      style: const TextStyle(
                        fontFamily: 'PlayfairDisplay',
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Semester ${widget.semester} • V-${widget.scheme}',
                      style: const TextStyle(color: Colors.grey, fontSize: 13, letterSpacing: 1.2),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.push(context, FadePageRoute(page: const BookmarksScreen())),
                icon: const Icon(Icons.bookmark_rounded, color: Colors.white, size: 24),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.05),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: GlassCard(
          child: TextField(
            onChanged: search,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search subjects...',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
              prefixIcon: const Icon(Icons.search_rounded, color: Colors.greenAccent, size: 20),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubjectList() {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final subject = filteredSubjects[index];
            return TweenAnimationBuilder(
              duration: Duration(milliseconds: 600 + (index * 100)),
              curve: Curves.easeOutQuint,
              tween: Tween<double>(begin: 0, end: 1),
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 30 * (1 - value)),
                    child: child,
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: SubjectTile(subject: subject),
              ),
            );
          },
          childCount: filteredSubjects.length,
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
      width: size, height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: Center(
        child: Container(
          width: size * 0.8,
          height: size * 0.8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: color, blurRadius: 100, spreadRadius: 50)],
          ),
        ),
      ),
    );
  }
}
