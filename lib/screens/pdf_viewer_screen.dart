import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../core/firebase_pdf_helper.dart';
import '../core/pdf_helper.dart';
import '../widgets/glass_card.dart';

class PdfViewerScreen extends StatefulWidget {
  final String title;
  final String path;
  final bool isFirebase;

  const PdfViewerScreen({
    super.key,
    required this.title,
    required this.path,
    this.isFirebase = false,
  });

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen>
    with TickerProviderStateMixin {
  String? localPath;
  bool isLoading = true;
  int? totalPages = 0;
  int? currentPage = 0;
  bool isReady = false;
  bool isFullScreen = false;
  bool isBookmarked = false;

  late AnimationController _headerController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeIn,
    );
    _headerController.forward();
    _preparePdf();
  }

  @override
  void dispose() {
    _headerController.dispose();
    super.dispose();
  }

  Future<void> _preparePdf() async {
    try {
      if (widget.isFirebase) {
        final path = await FirebasePdfHelper.loadPdf(widget.path);
        if (mounted) {
          setState(() {
            localPath = path;
            isLoading = false;
          });
        }
      } else {
        final path = await PdfHelper.loadAsset(widget.path);
        if (mounted) {
          setState(() {
            localPath = path;
            isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading PDF: $e')));
      }
    }
  }

  Future<void> _sharePdf() async {
    if (localPath != null) {
      await Share.shareXFiles([
        XFile(localPath!),
      ], text: 'Check out this Lab Manual: ${widget.title}');
    }
  }

  Future<void> _downloadPdf() async {
    if (localPath != null) {
      try {
        final dir = await getExternalStorageDirectory();
        if (dir != null) {
          final fileName = '${widget.title.replaceAll(' ', '_')}.pdf';
          final savePath = '${dir.path}/$fileName';
          await File(localPath!).copy(savePath);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Downloaded to: $savePath'),
                backgroundColor: Colors.greenAccent.withValues(alpha: 0.8),
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Download failed: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (!isFullScreen) ...[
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
                color: Colors.blueAccent.withValues(alpha: 0.08),
                size: 250,
              ),
            ),
          ],

          SafeArea(
            child: Column(
              children: [
                if (!isFullScreen) _buildHeader(),
                Expanded(
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isFullScreen ? 0 : 16,
                        vertical: isFullScreen ? 0 : 8,
                      ),
                      child: Container(
                        decoration: isFullScreen
                            ? null
                            : BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.05),
                                ),
                              ),
                        child: GlassCard(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(
                              isFullScreen ? 0 : 12,
                            ),
                            child: Stack(
                              children: [
                                if (isLoading)
                                  const Center(
                                    child: CircularProgressIndicator(
                                      color: Colors.greenAccent,
                                    ),
                                  )
                                else if (localPath != null)
                                  PDFView(
                                    filePath: localPath,
                                    enableSwipe: true,
                                    swipeHorizontal: false,
                                    autoSpacing: true,
                                    pageFling: true,
                                    backgroundColor: Colors.transparent,
                                    onRender: (pages) {
                                      setState(() {
                                        totalPages = pages;
                                        isReady = true;
                                      });
                                    },
                                    onPageChanged: (int? page, int? total) {
                                      setState(() {
                                        currentPage = page;
                                      });
                                    },
                                  )
                                else
                                  const Center(
                                    child: Text(
                                      'Failed to load PDF',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),

                                if (isReady)
                                  Positioned(
                                    bottom: 16,
                                    right: 16,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(
                                          alpha: 0.6,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: Colors.greenAccent.withValues(
                                            alpha: 0.3,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        '${(currentPage ?? 0) + 1} / $totalPages',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),

                                if (isFullScreen)
                                  Positioned(
                                    top: 16,
                                    left: 16,
                                    child: IconButton(
                                      onPressed: () =>
                                          setState(() => isFullScreen = false),
                                      icon: const Icon(
                                        Icons.close_fullscreen_rounded,
                                        color: Colors.white54,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (!isFullScreen) _buildBottomControls(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
                  widget.title,
                  style: const TextStyle(
                    fontFamily: 'PlayfairDisplay',
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.visible,
                ),
                const Text(
                  'Lab Manual Document',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _sharePdf,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.greenAccent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.greenAccent.withValues(alpha: 0.2),
                ),
              ),
              child: const Icon(
                Icons.share_rounded,
                color: Colors.greenAccent,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _controlBtn(
            isBookmarked
                ? Icons.bookmark_rounded
                : Icons.bookmark_border_rounded,
            'Bookmark',
            () {
              setState(() => isBookmarked = !isBookmarked);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isBookmarked
                        ? 'Added to Bookmarks'
                        : 'Removed from Bookmarks',
                  ),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
            color: isBookmarked ? Colors.orangeAccent : null,
          ),
          _controlBtn(
            Icons.download_for_offline_outlined,
            'Download',
            _downloadPdf,
          ),
          _controlBtn(Icons.fullscreen_rounded, 'Full Screen', () {
            setState(() => isFullScreen = true);
          }),
        ],
      ),
    );
  }

  Widget _controlBtn(
    IconData icon,
    String label,
    VoidCallback onTap, {
    Color? color,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: color ?? Colors.white.withValues(alpha: 0.5),
            size: 26,
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.3),
              fontSize: 11,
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
