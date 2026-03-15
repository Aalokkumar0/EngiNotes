import 'package:flutter/material.dart';
import '../models/subject.dart';
import '../screens/subject_detail_screen.dart';
import '../core/page_transition.dart';
import '../core/bookmark_helper.dart';
import 'glass_card.dart';

class SubjectTile extends StatefulWidget {
  final Subject subject;

  const SubjectTile({super.key, required this.subject});

  @override
  State<SubjectTile> createState() => _SubjectTileState();
}

class _SubjectTileState extends State<SubjectTile> {
  bool bookmarked = false;

  @override
  void initState() {
    super.initState();
    _checkBookmark();
  }

  Future<void> _checkBookmark() async {
    final status = await BookmarkHelper.isBookmarked(widget.subject.name);
    setState(() {
      bookmarked = status;
    });
  }

  Future<void> toggleBookmark() async {
    await BookmarkHelper.toggleBookmark(widget.subject.name);
    _checkBookmark();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: GlassCard(
        child: ListTile(
          title: Text(widget.subject.name),
          subtitle: Text(
            '${widget.subject.code} • ${widget.subject.difficulty}',
          ),
          trailing: IconButton(
            icon: Icon(
              bookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: Colors.greenAccent,
            ),
            onPressed: toggleBookmark,
          ),
          onTap: () {
            Navigator.push(
              context,
              FadePageRoute(
                page: SubjectDetailScreen(subject: widget.subject),
              ),
            );
          },
        ),
      ),
    );
  }
}
