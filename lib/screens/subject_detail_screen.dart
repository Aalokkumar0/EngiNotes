import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/subject.dart';
import '../core/pdf_helper.dart';
import '../core/recent_helper.dart';
import 'pdf_viewer_screen.dart';
import 'video_player_screen.dart';
import '../widgets/glass_card.dart';

class SubjectDetailScreen extends StatefulWidget {
  final Subject subject;

  const SubjectDetailScreen({super.key, required this.subject});

  @override
  State<SubjectDetailScreen> createState() => _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends State<SubjectDetailScreen> {
  @override
  void initState() {
    super.initState();
    // Record this subject as recently viewed
    RecentHelper.addRecent(
      title: widget.subject.name,
      subtitle: '${widget.subject.code} • ${widget.subject.difficulty}',
      type: 'subject',
      metadata: {
        'name': widget.subject.name,
        'code': widget.subject.code,
        'difficulty': widget.subject.difficulty,
        'department': widget.subject.department,
        'semester': widget.subject.semester,
        'scheme': widget.subject.scheme,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080808),
      body: Stack(
        children: [
          Positioned(
            top: -100,
            right: -50,
            child: _CircleBlur(
              color: Colors.greenAccent.withValues(alpha: 0.1),
              size: 300,
            ),
          ),
          Positioned(
            bottom: -50,
            left: -50,
            child: _CircleBlur(
              color: Colors.blueAccent.withValues(alpha: 0.05),
              size: 250,
            ),
          ),

          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildAppBar(),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionTitle('OFFICIAL RESOURCES'),
                        const SizedBox(height: 16),
                        _resourceButton(
                          context,
                          icon: Icons.menu_book_rounded,
                          title: 'Subject Notes',
                          assetPath: 'assets/pdfs/dsa_notes.pdf',
                          color: Colors.greenAccent,
                        ),
                        _resourceButton(
                          context,
                          icon: Icons.description_rounded,
                          title: 'Syllabus Copy',
                          assetPath: 'assets/pdfs/dsa_notes.pdf',
                          color: Colors.blueAccent,
                        ),
                        _videoResourceButton(
                          context,
                          icon: Icons.play_circle_fill_rounded,
                          title: widget.subject.name,
                          url: 'https://www.youtube.com/watch?v=aCEC8X0r0L4',
                          color: Colors.redAccent,
                        ),

                        const SizedBox(height: 32),
                        _sectionTitle('COMMUNITY CONTRIBUTIONS'),
                        const SizedBox(height: 16),
                        _buildCommunityContributions(),
                      ],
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

  Widget _buildAppBar() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 24, 8),
        child: Row(
          children: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.subject.name,
                    style: const TextStyle(
                      fontFamily: 'PlayfairDisplay',
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '${widget.subject.code} • ${widget.subject.difficulty}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4),
                      fontSize: 12,
                      letterSpacing: 1.2,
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

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.4),
        fontSize: 11,
        fontWeight: FontWeight.bold,
        letterSpacing: 2,
      ),
    );
  }

  Widget _buildCommunityContributions() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('notes')
          .where('subjectCode', isEqualTo: widget.subject.code)
          .where('isApproved', isEqualTo: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.greenAccent),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return GlassCard(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Column(
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white.withValues(alpha: 0.1),
                    size: 40,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'No community notes yet.',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  Text(
                    'Be the first to contribute!',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.3),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          children: snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final title = data['title'] ?? 'Notes';
            final uploader = data['uploaderName'] ?? 'Anonymous';
            final pdfUrl = data['pdfUrl'];
            final videoUrl = data['videoUrl'];

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.purpleAccent.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.picture_as_pdf_rounded,
                              color: Colors.purpleAccent,
                              size: 20,
                            ),
                          ),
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
                                  'By $uploader',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.4),
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => _openPdf(title, pdfUrl),
                            icon: const Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: Colors.white24,
                              size: 16,
                            ),
                          ),
                        ],
                      ),
                      if (videoUrl != null &&
                          videoUrl.toString().isNotEmpty) ...[
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Divider(color: Colors.white10),
                        ),
                        InkWell(
                          onTap: () =>
                              _playVideo(widget.subject.name, videoUrl),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.play_circle_fill_rounded,
                                  color: Colors.redAccent,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                const Expanded(
                                  // Added Expanded to fix the overflow
                                  child: Text(
                                    'Watch Tutorial Video',
                                    style: TextStyle(
                                      color: Colors.redAccent,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.open_in_new_rounded,
                                  color: Colors.redAccent.withValues(
                                    alpha: 0.5,
                                  ),
                                  size: 14,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  void _openPdf(String title, String url) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            PdfViewerScreen(title: title, path: url, isFirebase: true),
      ),
    );
  }

  void _playVideo(String title, String url) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VideoPlayerScreen(title: title, videoUrl: url),
      ),
    );
  }

  Widget _resourceButton(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String assetPath,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        onTap: () async {
          final path = await PdfHelper.loadAsset(assetPath);
          if (!context.mounted) return;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  PdfViewerScreen(title: title, path: path, isFirebase: false),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                // Added Expanded for text safety
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white24,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _videoResourceButton(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String url,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        onTap: () => _playVideo(title, url),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                // Added Expanded for text safety
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white24,
                size: 16,
              ),
            ],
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
