import 'package:flutter/material.dart';
import '../widgets/glass_card.dart';
import '../core/pdf_generator.dart';
import '../core/recent_helper.dart';
import '../core/page_transition.dart';
import 'vtu_result_web_view_page.dart';
import 'dart:math';

enum ComparisonMode { usn, manual }

class SubjectMark {
  final TextEditingController nameController;
  final TextEditingController markAController;
  final TextEditingController markBController;

  SubjectMark({String initialName = ''})
    : nameController = TextEditingController(text: initialName),
      markAController = TextEditingController(),
      markBController = TextEditingController();

  void dispose() {
    nameController.dispose();
    markAController.dispose();
    markBController.dispose();
  }
}

class ResultComparisonScreen extends StatefulWidget {
  const ResultComparisonScreen({super.key});

  @override
  State<ResultComparisonScreen> createState() => _ResultComparisonScreenState();
}

class _ResultComparisonScreenState extends State<ResultComparisonScreen>
    with TickerProviderStateMixin {
  ComparisonMode _selectedMode = ComparisonMode.usn;

  final TextEditingController _studentAController = TextEditingController();
  final TextEditingController _studentBController = TextEditingController();
  final TextEditingController _usnAController = TextEditingController();
  final TextEditingController _usnBController = TextEditingController();

  final TextEditingController _saveSemController = TextEditingController();
  final TextEditingController _saveSgpaController = TextEditingController();

  final List<SubjectMark> _subjects = [
    SubjectMark(initialName: 'DSA'),
    SubjectMark(initialName: 'OS'),
    SubjectMark(initialName: 'DBMS'),
  ];

  bool _showResults = false;
  List<Map<String, dynamic>> _comparisonResults = [];
  String _overallWinnerText = '';
  String _finalFunnyMessage = '';
  Color _winnerColor = Colors.greenAccent;
  bool _isUSNComparison = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );
  }

  @override
  void dispose() {
    _studentAController.dispose();
    _studentBController.dispose();
    _usnAController.dispose();
    _usnBController.dispose();
    _saveSemController.dispose();
    _saveSgpaController.dispose();
    for (var s in _subjects) {
      s.dispose();
    }
    _animationController.dispose();
    super.dispose();
  }

  void _addSubject() {
    setState(() {
      _subjects.add(SubjectMark());
    });
  }

  void _removeSubject(int index) {
    if (_subjects.length > 1) {
      setState(() {
        _subjects[index].dispose();
        _subjects.removeAt(index);
      });
    }
  }

  void _compareResults() {
    FocusScope.of(context).unfocus();
    if (_selectedMode == ComparisonMode.manual) {
      _processManualComparison();
    } else {
      _processUSNComparison();
    }
  }

  void _processUSNComparison() async {
    final usnA = _usnAController.text.trim().toUpperCase();
    final usnB = _usnBController.text.trim().toUpperCase();

    if (usnA.isEmpty || usnB.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter both USNs!'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final recents = await RecentHelper.getRecent();
    final resultA = recents.firstWhere(
      (item) => item.type == 'result' && item.title.toUpperCase() == usnA,
      orElse: () => RecentItem(
        title: '',
        subtitle: '',
        type: '',
        timestamp: DateTime.now(),
      ),
    );
    final resultB = recents.firstWhere(
      (item) => item.type == 'result' && item.title.toUpperCase() == usnB,
      orElse: () => RecentItem(
        title: '',
        subtitle: '',
        type: '',
        timestamp: DateTime.now(),
      ),
    );

    if (resultA.title.isEmpty || resultB.title.isEmpty) {
      _showUSNMissingDialog(resultA.title.isEmpty ? usnA : usnB);
      return;
    }

    final metaA = resultA.metadata;
    final metaB = resultB.metadata;

    List<Map<String, dynamic>> finalResults = [];
    // int winsA = 0; // Unused
    // int winsB = 0; // Unused

    // 1. SGPA Comparison
    double sgpaA = double.tryParse(metaA?['sgpa']?.toString() ?? '0') ?? 0;
    double sgpaB = double.tryParse(metaB?['sgpa']?.toString() ?? '0') ?? 0;

    finalResults.add({
      'subject': 'Overall SGPA',
      'markA': sgpaA,
      'markB': sgpaB,
      'diff': (sgpaA - sgpaB).abs(),
      'winner': sgpaA > sgpaB ? usnA : (sgpaB > sgpaA ? usnB : 'Tie'),
      'message': sgpaA > sgpaB
          ? 'Absolute dominance in SGPA! 👑'
          : (sgpaB > sgpaA
                ? 'The leaderboard has changed! 🔥'
                : 'Perfectly matched! 🤝'),
    });

    // 2. Subject-wise Comparison
    final subjectsA = metaA?['subjects'] as List? ?? [];
    final subjectsB = metaB?['subjects'] as List? ?? [];

    for (var subA in subjectsA) {
      final nameA = subA['name']?.toString() ?? '';
      final markValA = double.tryParse(subA['marks']?.toString() ?? '0') ?? 0;

      // Find matching subject in B
      var subB = subjectsB.firstWhere(
        (s) =>
            s['name']?.toString().toLowerCase().trim() ==
            nameA.toLowerCase().trim(),
        orElse: () => null,
      );

      if (subB != null) {
        double markValB =
            double.tryParse(subB['marks']?.toString() ?? '0') ?? 0;
        String winner;
        if (markValA > markValB) {
          winner = usnA;
          // winsA++;
        } else if (markValB > markValA) {
          winner = usnB;
          // winsB++;
        } else {
          winner = 'Tie';
        }

        finalResults.add({
          'subject': nameA,
          'markA': markValA,
          'markB': markValB,
          'diff': (markValA - markValB).abs(),
          'winner': winner,
          'message': _getFunnyMessage(
            markValA > markValB,
            markValB > markValA,
            nameA,
          ),
        });
      }
    }

    setState(() {
      _isUSNComparison = true;
      _comparisonResults = finalResults;
      _studentAController.text = usnA;
      _studentBController.text = usnB;

      if (sgpaA > sgpaB) {
        _overallWinnerText = '$usnA is the Ultimate King! 🏆';
        _finalFunnyMessage = _getFinalJoke(true, false);
        _winnerColor = Colors.greenAccent;
      } else if (sgpaB > sgpaA) {
        _overallWinnerText = '$usnB Destroyed You! 💀';
        _finalFunnyMessage = _getFinalJoke(false, true);
        _winnerColor = Colors.blueAccent;
      } else {
        _overallWinnerText = 'It\'s a Mirror Image! 🤝';
        _finalFunnyMessage =
            'Did you guys sit together? Same energy, same grades! 😂';
        _winnerColor = Colors.purpleAccent;
      }
      _showResults = true;
    });
    _animationController.reset();
    _animationController.forward();
  }

  void _showUSNMissingDialog(String usn) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF121212),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Colors.white12),
        ),
        title: const Text(
          'Data Missing',
          style: TextStyle(color: Colors.white, fontFamily: 'PlayfairDisplay'),
        ),
        content: Text(
          'USN $usn details are not fully saved. Please go to Result Portal, check the result, and tap SAVE.',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'CANCEL',
              style: TextStyle(color: Colors.white38),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                FadePageRoute(page: const VTUResultWebViewPage()),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
            child: const Text('GO TO PORTAL'),
          ),
        ],
      ),
    );
  }

  void _processManualComparison() {
    List<Map<String, dynamic>> results = [];
    // int winsA = 0; // Unused
    // int winsB = 0; // Unused
    double totalA = 0;
    double totalB = 0;

    for (var sub in _subjects) {
      String subjectName = sub.nameController.text.isEmpty
          ? 'Unknown'
          : sub.nameController.text;
      double markA = double.tryParse(sub.markAController.text) ?? 0;
      double markB = double.tryParse(sub.markBController.text) ?? 0;
      totalA += markA;
      totalB += markB;

      String winner = markA > markB ? 'A' : (markB > markA ? 'B' : 'Tie');
      if (markA > markB) {
        // winsA++;
      } else if (markB > markA) {
        // winsB++;
      }

      results.add({
        'subject': subjectName,
        'markA': markA,
        'markB': markB,
        'diff': (markA - markB).abs(),
        'winner': winner == 'A'
            ? (_studentAController.text.isEmpty
                  ? 'Student A'
                  : _studentAController.text)
            : (winner == 'B'
                  ? (_studentBController.text.isEmpty
                        ? 'Student B'
                        : _studentBController.text)
                  : 'Tie'),
        'message': _getFunnyMessage(markA > markB, markB > markA, subjectName),
      });
    }

    setState(() {
      _isUSNComparison = false;
      _comparisonResults = results;
      if (totalA > totalB) {
        _overallWinnerText =
            '${_studentAController.text.isEmpty ? 'Student A' : _studentAController.text} Wins! 🏆';
        _finalFunnyMessage = _getFinalJoke(true, false);
        _winnerColor = Colors.greenAccent;
      } else if (totalB > totalA) {
        _overallWinnerText =
            '${_studentBController.text.isEmpty ? 'Student B' : _studentBController.text} Wins! 👑';
        _finalFunnyMessage = _getFinalJoke(false, true);
        _winnerColor = Colors.blueAccent;
      } else {
        _overallWinnerText = 'Legendary Tie! 🤝';
        _winnerColor = Colors.purpleAccent;
      }
      _showResults = true;
    });
    _animationController.reset();
    _animationController.forward();
  }

  String _getFunnyMessage(bool aWon, bool bWon, String subject) {
    if (!aWon && !bWon) return 'Peace in $subject. Same marks! 🏳️';
    final List<String> aWins = [
      'Absolute destruction in $subject! 💥',
      'You were just a spectator in $subject. 🍿',
      'Is $subject even a subject for you? EZ. 😎',
      'Calculated and crushed! 📈',
    ];
    final List<String> bWins = [
      'Took your crown in $subject! 👑',
      'Need some ice for that burn in $subject? 🧊',
      'Aced it while you were sleeping! 😴',
      'Built different in $subject! 🦾',
    ];
    final random = Random();
    return aWon
        ? aWins[random.nextInt(aWins.length)]
        : bWins[random.nextInt(bWins.length)];
  }

  String _getFinalJoke(bool aWon, bool bWon) {
    final List<String> aJokes = [
      'Stop scrolling reels and start scrolling notes! 😂',
      'Playing on Creative Mode while your friend is in Survival. 🎮',
      'Is it too late to change major to Sleeping? 😴',
      'Actually a robot sent from future to make you look bad. 🤖',
    ];
    final List<String> bJokes = [
      'Don\'t cry. Even Einstein had bad days... 💀',
      'Someone give them a participation trophy! 🥉',
      'Legend says they solve integration while sleeping. 🧮',
      'Unlocked "God Level". You\'re still in tutorial. 🕹️',
    ];
    final random = Random();
    return aWon
        ? aJokes[random.nextInt(aJokes.length)]
        : bJokes[random.nextInt(bJokes.length)];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned(
            top: -100,
            left: -50,
            child: _CircleBlur(
              color: Colors.purpleAccent.withValues(alpha: 0.1),
              size: 300,
            ),
          ),
          Positioned(
            bottom: -50,
            right: -50,
            child: _CircleBlur(
              color: Colors.orangeAccent.withValues(alpha: 0.08),
              size: 250,
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  _buildModeToggle(),
                  if (_selectedMode == ComparisonMode.usn)
                    _buildUSNSection()
                  else ...[
                    _buildStudentNamesSection(),
                    const SizedBox(height: 32),
                    _buildMarksEntrySection(),
                    const SizedBox(height: 20),
                    _buildAddSubjectButton(),
                  ],
                  const SizedBox(height: 32),
                  _buildCompareButton(),
                  if (_showResults) _buildResultsSection(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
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
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Result Battle',
                style: TextStyle(
                  fontFamily: 'PlayfairDisplay',
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                'Competitive Roasting Session 🔥',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildModeToggle() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 24),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _modeButton(
              ComparisonMode.usn,
              'By USN',
              Icons.fingerprint_rounded,
            ),
          ),
          Expanded(
            child: _modeButton(
              ComparisonMode.manual,
              'Manual',
              Icons.edit_rounded,
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeButton(ComparisonMode mode, String label, IconData icon) {
    bool isSelected = _selectedMode == mode;
    return GestureDetector(
      onTap: () => setState(() {
        _selectedMode = mode;
        _showResults = false;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.purpleAccent.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? Border.all(color: Colors.purpleAccent.withValues(alpha: 0.5))
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.purpleAccent : Colors.white38,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white38,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUSNSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          _inputField(
            _usnAController,
            'Enter Student A USN',
            Icons.person_outline_rounded,
            Colors.greenAccent,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'VERSUS',
              style: TextStyle(
                color: Colors.white24,
                fontWeight: FontWeight.bold,
                fontSize: 10,
                letterSpacing: 4,
              ),
            ),
          ),
          _inputField(
            _usnBController,
            'Enter Student B USN',
            Icons.person_outline_rounded,
            Colors.blueAccent,
          ),
        ],
      ),
    );
  }

  Widget _buildStudentNamesSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          _inputField(
            _studentAController,
            'Enter Your Name',
            Icons.flash_on_rounded,
            Colors.greenAccent,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'VERSUS',
              style: TextStyle(
                color: Colors.white24,
                fontWeight: FontWeight.bold,
                fontSize: 10,
                letterSpacing: 4,
              ),
            ),
          ),
          _inputField(
            _studentBController,
            'Enter Your Friend Name',
            Icons.local_fire_department_rounded,
            Colors.blueAccent,
          ),
        ],
      ),
    );
  }

  Widget _buildMarksEntrySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'BATTLE FIELDS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ),
            Text(
              '${_subjects.length} Subjects',
              style: const TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ..._subjects.asMap().entries.map((entry) {
          int idx = entry.key;
          SubjectMark sub = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Stack(
              children: [
                GlassCard(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                    child: Column(
                      children: [
                        TextField(
                          controller: sub.nameController,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Subject Name (e.g. DSA)',
                            hintStyle: TextStyle(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                            border: InputBorder.none,
                            icon: const Icon(
                              Icons.edit_note_rounded,
                              color: Colors.purpleAccent,
                              size: 20,
                            ),
                          ),
                        ),
                        const Divider(color: Colors.white10),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _markField(
                                sub.markAController,
                                'Marks A',
                                Colors.greenAccent,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _markField(
                                sub.markBController,
                                'Marks B',
                                Colors.blueAccent,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (_subjects.length > 1)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.redAccent,
                        size: 18,
                      ),
                      onPressed: () => _removeSubject(idx),
                    ),
                  ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildAddSubjectButton() {
    return GestureDetector(
      onTap: _addSubject,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          borderRadius: BorderRadius.circular(12),
          color: Colors.white.withValues(alpha: 0.02),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_circle_outline_rounded,
              color: Colors.purpleAccent,
              size: 20,
            ),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                'Add Another Subject',
                style: TextStyle(color: Colors.white60, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _markField(
    TextEditingController controller,
    String hint,
    Color color,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: Colors.white.withValues(alpha: 0.2),
            fontSize: 12,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _inputField(
    TextEditingController controller,
    String hint,
    IconData icon,
    Color color,
  ) {
    return TextField(
      controller: controller,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: color, size: 20),
        hintText: hint,
        hintStyle: TextStyle(
          color: Colors.white.withValues(alpha: 0.2),
          fontSize: 14,
        ),
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
      ),
    );
  }

  Widget _buildCompareButton() {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [
            Colors.purpleAccent,
            Colors.deepPurpleAccent,
            Colors.blueAccent,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.purpleAccent.withValues(alpha: 0.4),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _compareResults,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: const Text(
          'START THE BATTLE 🛡️',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildResultsSection() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 48),
          const Center(
            child: Text(
              '━━━━  BATTLE STATS  ━━━━',
              style: TextStyle(
                color: Colors.white24,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ),
          const SizedBox(height: 24),
          ..._comparisonResults.map((res) => _buildResultRow(res)),
          const SizedBox(height: 40),
          _buildFinalVerdict(),
          const SizedBox(height: 24),
          _buildDownloadBtn(context, 'Battle Report', () async {
            await PdfGenerator.generateComparisonPdf(
              studentA: _isUSNComparison
                  ? _usnAController.text
                  : (_studentAController.text.isEmpty
                        ? 'Student A'
                        : _studentAController.text),
              studentB: _isUSNComparison
                  ? _usnBController.text
                  : (_studentBController.text.isEmpty
                        ? 'Student B'
                        : _studentBController.text),
              results: _comparisonResults,
              overallWinner: _overallWinnerText,
              funnyMessage: _finalFunnyMessage,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildResultRow(Map<String, dynamic> res) {
    String nameA = _isUSNComparison
        ? _usnAController.text
        : (_studentAController.text.isEmpty
              ? 'Student A'
              : _studentAController.text);
    // String nameB = ...; // Unused
    bool aWon = res['winner'] == nameA;
    bool tie = res['winner'] == 'Tie';
    Color resColor = tie
        ? Colors.purpleAccent
        : (aWon ? Colors.greenAccent : Colors.blueAccent);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      res['subject'].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                        letterSpacing: 1,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: resColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: resColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      tie ? 'EQUAL' : '${res['winner']} EXTRA',
                      style: TextStyle(
                        color: resColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _scoreBadge('A', res['markA'], Colors.greenAccent),
                  const SizedBox(width: 12),
                  _scoreBadge('B', res['markB'], Colors.blueAccent),
                  const Spacer(),
                  if (!tie)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '+${res['diff'].toStringAsFixed(0)} pts',
                        style: TextStyle(
                          color: resColor.withValues(alpha: 0.8),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                res['message'],
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _scoreBadge(String label, dynamic score, Color color) {
    String scoreStr = score is double
        ? score.toStringAsFixed(2)
        : score.toString();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            scoreStr,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinalVerdict() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(colors: [_winnerColor, Colors.purpleAccent]),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.auto_awesome_rounded,
              color: Colors.orangeAccent,
              size: 32,
            ),
            const SizedBox(height: 16),
            const Text(
              'THE ULTIMATE TRUTH',
              style: TextStyle(
                color: Colors.white38,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 3,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _overallWinnerText,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _winnerColor,
                fontSize: 24,
                fontWeight: FontWeight.w900,
                fontFamily: 'PlayfairDisplay',
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _winnerColor.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _winnerColor.withValues(alpha: 0.1)),
              ),
              child: Text(
                _finalFunnyMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  height: 1.6,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDownloadBtn(
    BuildContext context,
    String title,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Generating $title...'),
            backgroundColor: Colors.purpleAccent,
            duration: const Duration(seconds: 1),
          ),
        );
        onTap();
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.greenAccent.withValues(alpha: 0.2),
              Colors.blueAccent.withValues(alpha: 0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.3)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.download_rounded, color: Colors.greenAccent, size: 20),
            SizedBox(width: 10),
            Text(
              'Download Report',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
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
