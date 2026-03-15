import 'package:flutter/material.dart';
import '../core/bookmark_helper.dart';
import '../core/json_helper.dart';
import '../models/subject.dart';
import '../widgets/subject_tile.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  List<Subject> bookmarkedSubjects = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadBookmarks();
  }

  Future<void> loadBookmarks() async {
    final bookmarkedNames = await BookmarkHelper.getBookmarks();
    final allSubjects = await JsonHelper.getAllSubjects();
    
    bookmarkedSubjects = allSubjects
        .where((s) => bookmarkedNames.contains(s.name))
        .toList();
        
    if (mounted) setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned(top: -100, left: -50, child: _CircleBlur(color: Colors.orangeAccent.withValues(alpha: 0.1), size: 300)),
          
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
                  expandedHeight: 80,
                  floating: true,
                  flexibleSpace: const FlexibleSpaceBar(
                    centerTitle: true,
                    title: Text('Bookmarks', 
                      style: TextStyle(fontFamily: 'PlayfairDisplay', fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20)),
                  ),
                ),
                if (isLoading)
                  const SliverFillRemaining(child: Center(child: CircularProgressIndicator(color: Colors.orangeAccent)))
                else if (bookmarkedSubjects.isEmpty)
                  SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.bookmark_outline_rounded, size: 64, color: Colors.white.withValues(alpha: 0.1)),
                          const SizedBox(height: 16),
                          const Text('No bookmarks saved yet', style: TextStyle(color: Colors.white38, fontSize: 16)),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: SubjectTile(subject: bookmarkedSubjects[index]),
                        ),
                        childCount: bookmarkedSubjects.length,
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
