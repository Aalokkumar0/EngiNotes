import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../widgets/glass_card.dart';
import 'calculator_screen.dart';
import 'result_comparison_screen.dart';
import 'recent_screen.dart';
import '../core/page_transition.dart';
import '../core/recent_helper.dart';

import 'dart:convert';

class VTUResultWebViewPage extends StatefulWidget {
  final String? initialUsn;
  const VTUResultWebViewPage({super.key, this.initialUsn});

  @override
  State<VTUResultWebViewPage> createState() => _VTUResultWebViewPageState();
}

class _VTUResultWebViewPageState extends State<VTUResultWebViewPage>
    with TickerProviderStateMixin {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _hasError = false;
  String _errorDescription = '';
  double _progress = 0;
  bool _isResultVisible = false;
  bool _showActions = true;

  final TextEditingController _usnController = TextEditingController();
  Map<String, dynamic> _scrapedData = {};

  late AnimationController _toolbarController;
  late Animation<Offset> _toolbarSlideAnimation;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _initController();

    _toolbarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _toolbarSlideAnimation =
        Tween<Offset>(begin: const Offset(0, 1.5), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _toolbarController,
            curve: Curves.easeOutCubic,
          ),
        );

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );

    _toolbarController.forward();
    _fadeController.forward();
  }

  void _initController() {
    _controller = WebViewController();

    // Unimplemented on Web: setJavaScriptMode, enableZoom, setUserAgent, setBackgroundColor
    if (!kIsWeb) {
      _controller
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..enableZoom(true)
        ..setUserAgent(
          "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36",
        )
        ..setBackgroundColor(Colors.white);
    }

    _controller
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            if (mounted) setState(() => _progress = progress / 100);
          },
          onPageStarted: (String url) {
            if (mounted) {
              setState(() {
                _isLoading = true;
                _hasError = false;
              });
            }
          },
          onPageFinished: (String url) async {
            if (mounted) {
              setState(() => _isLoading = false);
              _injectBeauty();
              _detectResultPresence();

              if (widget.initialUsn != null) {
                _controller.runJavaScript("""
                  (function() {
                    var usnField = document.querySelector('input[name="lns"]');
                    if (usnField) usnField.value = "${widget.initialUsn}";
                  })();
                """);
              }
            }
          },
          onWebResourceError: (WebResourceError error) {
            if (mounted) {
              setState(() {
                _isLoading = false;
                _hasError = true;
                _errorDescription = error.description;
              });
            }
          },
        ),
      )
      ..loadRequest(Uri.parse('https://results.vtu.ac.in/JJEcbcs25/index.php'));
  }

  Future<void> _detectResultPresence() async {
    try {
      final Object result = await _controller.runJavaScriptReturningResult(
        "document.querySelectorAll('table').length > 1 ? 'true' : 'false'",
      );

      final String resultStr = result.toString();

      if (resultStr.contains('true')) {
        if (mounted) {
          setState(() {
            _isResultVisible = true;
            _showActions = false;
          });
          _toolbarController.reverse();
        }
      } else {
        if (mounted) {
          setState(() {
            _isResultVisible = false;
            _showActions = true;
          });
          _toolbarController.forward();
        }
      }
    } catch (_) {}
  }

  void _injectBeauty() {
    _controller.runJavaScript("""
      (function() {
        var meta = document.querySelector('meta[name="viewport"]');
        if (!meta) {
          meta = document.createElement('meta');
          meta.name = 'viewport';
          document.getElementsByTagName('head')[0].appendChild(meta);
        }
        meta.content = 'width=1200, initial-scale=0.35, maximum-scale=5.0, user-scalable=yes';

        var style = document.createElement('style');
        style.innerHTML = `
          * { -webkit-tap-highlight-color: transparent; }
          body { 
            font-family: 'Segoe UI', Roboto, Helvetica, Arial, sans-serif !important; 
            background: #ffffff !important; 
            margin: 0 !important; 
            padding: 20px !important;
            color: #333 !important;
            display: block !important;
            min-width: 1200px !important;
          }
          .navbar, header, footer, .vtu-logo-header, center img[src*='logo'], .btn-danger, #reset_btn, br { 
            display: none !important; 
          }
          div, table, body, td { 
            background-image: none !important; 
            background-color: transparent !important; 
          }
          table { 
            width: 100% !important; 
            max-width: 1150px !important;
            margin: 0 auto 20px auto !important;
            box-shadow: 0 4px 20px rgba(0,0,0,0.08) !important;
            border-radius: 8px !important;
            border: 1px solid #ddd !important;
            overflow: visible !important;
          }
          table { border-collapse: collapse !important; width: 100% !important; }
          th { 
            background: #f1f3f5 !important; 
            color: #212529 !important; 
            border: 1px solid #dee2e6 !important;
            padding: 15px 10px !important;
            font-size: 14px !important;
            font-weight: bold !important;
          }
          td { 
            border: 1px solid #dee2e6 !important;
            padding: 12px 10px !important;
            font-size: 15px !important;
            color: #333 !important;
          }
          input[type="text"], input[type="password"], select {
            height: 50px !important;
            border: 1.5px solid #ccc !important;
            padding: 0 15px !important;
            border-radius: 8px !important;
            font-size: 18px !important;
          }
          input[type="submit"] {
            height: 55px !important;
            background: #6200EE !important;
            color: white !important;
            border: none !important;
            border-radius: 8px !important;
            font-weight: bold !important;
            font-size: 18px !important;
            cursor: pointer !important;
          }
          img[src*='captcha'] { border: 1px solid #ccc !important; border-radius: 8px !important; margin: 10px 0 !important; }
        `;
        document.head.appendChild(style);
      })();
    """);
  }

  void _toggleActions() {
    setState(() {
      _showActions = !_showActions;
    });
    if (_showActions) {
      _toolbarController.forward();
    } else {
      _toolbarController.reverse();
    }
  }

  @override
  void dispose() {
    _toolbarController.dispose();
    _fadeController.dispose();
    _usnController.dispose();
    super.dispose();
  }

  Future<void> _handleSmartSave() async {
    try {
      final Object result = await _controller.runJavaScriptReturningResult("""
        (function() {
          var data = { usn: '', name: '', sem: '', sgpa: '', subjects: [] };
          var allText = document.body.innerText;
          
          var usnMatch = allText.match(/[1-4][A-Z]{2}\\d{2}[A-Z]{2}\\d{3}/i);
          if (usnMatch) data.usn = usnMatch[0].toUpperCase();
          
          var nameMatch = allText.match(/Student Name\\s*:\\s*([^\\n\\r]+)/i);
          if (nameMatch) data.name = nameMatch[1].trim();

          var semMatch = allText.match(/Semester\\s*:\\s*(\\d+)/i);
          if (semMatch) data.sem = semMatch[1];

          var sgpaMatch = allText.match(/SGPA\\s*:\\s*(\\d+\\.\\d+)/i);
          if (sgpaMatch) data.sgpa = sgpaMatch[1];

          var tables = document.querySelectorAll('table');
          for (var t = 0; t < tables.length; t++) {
            var rows = tables[t].querySelectorAll('tr');
            var isSubjectTable = false;
            for(var i=0; i<rows.length; i++) {
               if(rows[i].innerText.toLowerCase().includes('subject name') || rows[i].innerText.toLowerCase().includes('subject code')) {
                 isSubjectTable = true; break;
               }
            }
            
            if (isSubjectTable) {
              for (var r = 0; r < rows.length; r++) {
                var cells = rows[r].querySelectorAll('td');
                if (cells.length >= 5) {
                  var subName = cells[1].innerText.trim();
                  var marks = cells[4].innerText.trim();
                  if (subName && marks && !subName.toLowerCase().includes('subject name')) {
                    data.subjects.push({
                      name: subName,
                      marks: marks
                    });
                  }
                }
              }
            }
          }
          return JSON.stringify(data);
        })()
      """);

      String cleanJson = result.toString();
      if (cleanJson.startsWith('"') && cleanJson.endsWith('"')) {
        cleanJson = cleanJson
            .substring(1, cleanJson.length - 1)
            .replaceAll('\\\\"', '"')
            .replaceAll('\\\\', '');
      }

      _scrapedData = jsonDecode(cleanJson);
      _usnController.text = _scrapedData['usn'] ?? '';

      if (!mounted) return;

      if (_usnController.text.isEmpty && !_isResultVisible) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('📌 Result not detected! Submit USN first.'),
            backgroundColor: Colors.orangeAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      _showSmartConfirmSheet();
    } catch (e) {
      _showSmartConfirmSheet();
    }
  }

  void _showSmartConfirmSheet() {
    final bool hasData = _usnController.text.isNotEmpty;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: const BoxDecoration(
            color: Color(0xFF0F0F0F),
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                hasData ? 'Review Result Data' : 'Enter USN',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'PlayfairDisplay',
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'We will save USN, SGPA, and all subject marks for battle comparison.',
                style: TextStyle(color: Colors.white38, fontSize: 13),
              ),
              const SizedBox(height: 32),

              if (hasData) ...[
                _infoDisplayRow(
                  'USN',
                  _usnController.text,
                  Icons.fingerprint_rounded,
                ),
                if (_scrapedData['sgpa'] != null &&
                    _scrapedData['sgpa'].toString().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _infoDisplayRow(
                    'Detected SGPA',
                    _scrapedData['sgpa'],
                    Icons.auto_awesome_rounded,
                  ),
                ],
                if (_scrapedData['subjects'] != null &&
                    (_scrapedData['subjects'] as List).isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _infoDisplayRow(
                    'Subjects Scraped',
                    '${(_scrapedData['subjects'] as List).length} subjects found',
                    Icons.list_alt_rounded,
                  ),
                ],
              ] else
                _manualInputField(
                  'USN',
                  'Enter USN',
                  Icons.fingerprint_rounded,
                  _usnController,
                ),

              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _handleSaveRecord,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text(
                    'SAVE TO HISTORY',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoDisplayRow(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueAccent, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Colors.white38, fontSize: 10),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleSaveRecord() async {
    final usn = _usnController.text.trim().toUpperCase();

    if (usn.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter USN!')));
      return;
    }

    String subtitle = 'Recorded from Portal';
    if (_scrapedData['sgpa'] != null &&
        _scrapedData['sgpa'].toString().isNotEmpty) {
      subtitle =
          'SGPA: ${_scrapedData['sgpa']} | ${_scrapedData['subjects'].length} Subjects';
    }

    await RecentHelper.addRecent(
      title: usn,
      subtitle: subtitle,
      type: 'result',
      metadata: _scrapedData,
    );

    if (mounted) {
      Navigator.pop(context);
      _usnController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Result & Subject Marks Saved! 🔥',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.greenAccent.withValues(alpha: 0.8),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          action: SnackBarAction(
            label: 'VIEW',
            textColor: Colors.white,
            onPressed: () {
              Navigator.push(
                context,
                FadePageRoute(page: const RecentScreen()),
              );
            },
          ),
        ),
      );
    }
  }

  Widget _manualInputField(
    String label,
    String hint,
    IconData icon,
    TextEditingController controller,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        keyboardType: TextInputType.text,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.blueAccent, size: 18),
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white38, fontSize: 12),
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white10),
          border: InputBorder.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (await _controller.canGoBack()) {
          await _controller.goBack();
        } else {
          if (context.mounted) Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            Positioned(
              top: -100,
              right: -50,
              child: _CircleBlur(
                color: Colors.blueAccent.withValues(alpha: 0.1),
                size: 300,
              ),
            ),
            Positioned(
              bottom: 100,
              left: -50,
              child: _CircleBlur(
                color: Colors.purpleAccent.withValues(alpha: 0.08),
                size: 250,
              ),
            ),

            SafeArea(
              child: Column(
                children: [
                  _buildAppBar(),
                  if (_isLoading && _progress > 0)
                    LinearProgressIndicator(
                      value: _progress,
                      backgroundColor: Colors.transparent,
                      color: Colors.blueAccent,
                      minHeight: 2,
                    ),

                  Expanded(
                    child: Stack(
                      children: [
                        Container(
                          color: Colors.white,
                          child: WebViewWidget(controller: _controller),
                        ),
                        if (_isLoading)
                          Container(
                            color: Colors.black.withValues(alpha: 0.8),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: Colors.blueAccent,
                              ),
                            ),
                          ),
                        if (_hasError) _buildErrorState(),
                        if (!_isLoading &&
                            !_hasError &&
                            !isKeyboardVisible &&
                            _showActions)
                          Positioned(
                            top: 10,
                            left: 10,
                            child: FadeTransition(
                              opacity: _fadeAnimation,
                              child: _buildVerifiedBadge(),
                            ),
                          ),
                      ],
                    ),
                  ),

                  SlideTransition(
                    position: _toolbarSlideAnimation,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      height: isKeyboardVisible || !_showActions ? 0 : null,
                      child: Opacity(
                        opacity: isKeyboardVisible || !_showActions ? 0 : 1,
                        child: _buildActionToolbar(),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (_isResultVisible && !isKeyboardVisible)
              Positioned(
                bottom: 12,
                right: 12,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 500),
                  builder: (context, value, child) {
                    return Transform.scale(
                      scale: value,
                      child: FloatingActionButton.small(
                        onPressed: _toggleActions,
                        backgroundColor: Colors.blueAccent.withValues(
                          alpha: 0.9,
                        ),
                        elevation: 4,
                        child: Icon(
                          _showActions
                              ? Icons.keyboard_arrow_down_rounded
                              : Icons.menu_open_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 16, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () async {
              if (await _controller.canGoBack()) {
                await _controller.goBack();
              } else {
                if (mounted) Navigator.pop(context);
              }
            },
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 4),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'VTU Result Portal',
                  style: TextStyle(
                    fontFamily: 'PlayfairDisplay',
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Official Results • JJE CBCS 2025',
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 10,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.refresh_rounded,
              color: Colors.blueAccent,
              size: 24,
            ),
            onPressed: () => _controller.reload(),
          ),
        ],
      ),
    );
  }

  Widget _buildVerifiedBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1B5E20).withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.3)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.verified_user_rounded,
            color: Colors.greenAccent,
            size: 12,
          ),
          SizedBox(width: 6),
          Text(
            'TRUSTED SOURCE',
            style: TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.all(32),
      child: Center(
        child: GlassCard(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off_rounded,
                  color: Colors.redAccent,
                  size: 48,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Portal Unreachable',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _errorDescription,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white38, fontSize: 12),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => _controller.reload(),
                  child: const Text('Retry Connection'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionToolbar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
        ),
      ),
      child: Row(
        children: [
          _toolbarBtnCompact(
            icon: Icons.calculate_rounded,
            label: 'SGPA',
            color: Colors.purpleAccent,
            onTap: () => Navigator.push(
              context,
              FadePageRoute(page: const CalculatorScreen()),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: GestureDetector(
              onTap: _handleSmartSave,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.greenAccent.withValues(alpha: 0.3),
                      Colors.blueAccent.withValues(alpha: 0.15),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.greenAccent.withValues(alpha: 0.4),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.greenAccent.withValues(alpha: 0.1),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_task_rounded,
                        color: Colors.greenAccent,
                        size: 16,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'SAVE RESULT',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          _toolbarBtnCompact(
            icon: Icons.bolt_rounded,
            label: 'Battle',
            color: Colors.blueAccent,
            onTap: () => Navigator.push(
              context,
              FadePageRoute(page: const ResultComparisonScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _toolbarBtnCompact({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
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
