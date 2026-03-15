import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/glass_card.dart';
import '../core/pdf_generator.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usnController = TextEditingController();
  final TextEditingController _courseController = TextEditingController();
  final TextEditingController _semesterController = TextEditingController();
  final TextEditingController _departmentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSavedInfo();
    _tabController = TabController(length: 2, vsync: this);
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );
    _fadeController.forward();
  }

  Future<void> _loadSavedInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nameController.text = prefs.getString('calc_name') ?? '';
      _usnController.text = prefs.getString('calc_usn') ?? '';
      _courseController.text = prefs.getString('calc_course') ?? '';
      _semesterController.text = prefs.getString('calc_semester') ?? '';
      _departmentController.text = prefs.getString('calc_department') ?? '';
    });
  }

  Future<void> _saveInfo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('calc_name', _nameController.text);
    await prefs.setString('calc_usn', _usnController.text);
    await prefs.setString('calc_course', _courseController.text);
    await prefs.setString('calc_semester', _semesterController.text);
    await prefs.setString('calc_department', _departmentController.text);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _fadeController.dispose();
    _nameController.dispose();
    _usnController.dispose();
    _courseController.dispose();
    _semesterController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned(
            top: -100,
            right: -50,
            child: _CircleBlur(
              color: Colors.purpleAccent.withValues(alpha: 0.1),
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

          SafeArea(
            child: Column(
              children: [
                _buildAppBar(),
                _buildTabBar(),
                Expanded(
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        SGPACalculator(
                          userName: _nameController,
                          userUSN: _usnController,
                          userCourse: _courseController,
                          userSemester: _semesterController,
                          userDepartment: _departmentController,
                          onInfoChanged: _saveInfo,
                        ),
                        CGPACalculator(
                          userName: _nameController,
                          userUSN: _usnController,
                          userCourse: _courseController,
                          userSemester: _semesterController,
                          userDepartment: _departmentController,
                          onInfoChanged: _saveInfo,
                        ),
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
    return Padding(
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
          const Expanded(
            child: Text(
              'Calculator',
              style: TextStyle(
                fontFamily: 'PlayfairDisplay',
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: TabBar(
        controller: _tabController,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              Colors.purpleAccent.withValues(alpha: 0.8),
              Colors.blueAccent.withValues(alpha: 0.8),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.purpleAccent.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        labelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14,
          letterSpacing: 1,
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white.withValues(alpha: 0.4),
        tabs: const [
          Tab(text: 'SGPA'),
          Tab(text: 'CGPA'),
        ],
      ),
    );
  }
}

class SGPACalculator extends StatefulWidget {
  final TextEditingController userName;
  final TextEditingController userUSN;
  final TextEditingController userCourse;
  final TextEditingController userSemester;
  final TextEditingController userDepartment;
  final VoidCallback onInfoChanged;

  const SGPACalculator({
    super.key,
    required this.userName,
    required this.userUSN,
    required this.userCourse,
    required this.userSemester,
    required this.userDepartment,
    required this.onInfoChanged,
  });

  @override
  State<SGPACalculator> createState() => _SGPACalculatorState();
}

class _SGPACalculatorState extends State<SGPACalculator> {
  final List<SubjectInput> _subjects = [
    SubjectInput(),
    SubjectInput(),
    SubjectInput(),
  ];
  double _sgpa = 0.0;

  String _getGrade(double marks) {
    if (marks >= 90) return 'O';
    if (marks >= 80) return 'A+';
    if (marks >= 70) return 'A';
    if (marks >= 60) return 'B+';
    if (marks >= 55) return 'B';
    if (marks >= 50) return 'C';
    if (marks >= 40) return 'P';
    return 'F';
  }

  double _getGradePoint(double marks) {
    if (marks >= 90) return 10;
    if (marks >= 80) return 9;
    if (marks >= 70) return 8;
    if (marks >= 60) return 7;
    if (marks >= 55) return 6;
    if (marks >= 50) return 5;
    if (marks >= 40) return 4;
    return 0;
  }

  void _calculateSGPA() {
    double totalPoints = 0;
    double totalCredits = 0;
    for (var subject in _subjects) {
      double credits = double.tryParse(subject.creditController.text) ?? 0;
      double marks = double.tryParse(subject.marksController.text) ?? 0;
      double gp = _getGradePoint(marks);
      totalPoints += (credits * gp);
      totalCredits += credits;
    }
    setState(() => _sgpa = totalCredits > 0 ? totalPoints / totalCredits : 0.0);
  }

  Future<void> _downloadReport() async {
    final List<Map<String, String>> data = _subjects.asMap().entries.map((e) {
      double marks = double.tryParse(e.value.marksController.text) ?? 0;
      return {
        'subject': e.value.nameController.text.isEmpty
            ? 'Subject ${e.key + 1}'
            : e.value.nameController.text,
        'credits': e.value.creditController.text.isEmpty
            ? '0'
            : e.value.creditController.text,
        'gp': _getGradePoint(marks).toStringAsFixed(0),
        'marks': e.value.marksController.text.isEmpty
            ? '0'
            : e.value.marksController.text,
        'grade': _getGrade(marks),
      };
    }).toList();

    await PdfGenerator.generateResultPdf(
      title: 'SGPA Statement of Marks',
      studentName: widget.userName.text,
      studentUSN: widget.userUSN.text,
      studentCourse: widget.userCourse.text,
      studentSemester: widget.userSemester.text,
      studentDepartment: widget.userDepartment.text,
      resultValue: _sgpa.toStringAsFixed(2),
      data: data,
      isSGPA: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildUserInfoSection(
            widget.userName,
            widget.userUSN,
            widget.userCourse,
            widget.userSemester,
            widget.userDepartment,
            widget.onInfoChanged,
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'SEMESTER DETAILS',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.purpleAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.purpleAccent.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  '${_subjects.length} Subjects',
                  style: const TextStyle(
                    color: Colors.purpleAccent,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ..._subjects.asMap().entries.map(
            (entry) => _buildSubjectCard(entry.key),
          ),
          const SizedBox(height: 12),
          _buildAddButton(
            label: 'Add New Subject',
            icon: Icons.add_rounded,
            color: Colors.purpleAccent,
            onTap: () => setState(() => _subjects.add(SubjectInput())),
          ),
          const SizedBox(height: 32),
          _ResultSection(
            label: 'Estimated SGPA',
            value: _sgpa.toStringAsFixed(2),
            color: Colors.purpleAccent,
          ),
          const SizedBox(height: 20),
          _buildDownloadBtn(context, 'SGPA Marks Card', _downloadReport),
        ],
      ),
    );
  }

  Widget _buildSubjectCard(int index) {
    final subject = _subjects[index];
    double marks = double.tryParse(subject.marksController.text) ?? 0;
    String grade = _getGrade(marks);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + (index * 100)),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(
          scale: 0.8 + (0.2 * value),
          child: Opacity(opacity: value.clamp(0.0, 1.0), child: child),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: GlassCard(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.03),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.purpleAccent,
                            Colors.blueAccent.withValues(alpha: 0.6),
                          ],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.purpleAccent.withValues(alpha: 0.3),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SUBJECT NAME',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.4),
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                          TextField(
                            controller: subject.nameController,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              hintText: 'e.g. Machine Learning',
                              hintStyle: TextStyle(
                                color: Colors.white.withValues(alpha: 0.1),
                                fontSize: 14,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (marks > 0)
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 300),
                        builder: (context, value, child) => Transform.scale(
                          scale: value,
                          child: Opacity(
                            opacity: value.clamp(0.0, 1.0),
                            child: child,
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.greenAccent.withValues(alpha: 0.2),
                                Colors.greenAccent.withValues(alpha: 0.05),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.greenAccent.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            'Grade: $grade',
                            style: const TextStyle(
                              color: Colors.greenAccent,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    if (_subjects.length > 1)
                      IconButton(
                        onPressed: () {
                          setState(() => _subjects.removeAt(index));
                          _calculateSGPA();
                        },
                        icon: Icon(
                          Icons.close_rounded,
                          color: Colors.white.withValues(alpha: 0.3),
                          size: 20,
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildModernInput(
                        controller: subject.creditController,
                        label: 'CREDITS',
                        hint: '0',
                        icon: Icons.star_outline_rounded,
                        onChanged: (_) => _calculateSGPA(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildModernInput(
                        controller: subject.marksController,
                        label: 'MARKS',
                        hint: '0-100',
                        icon: Icons.analytics_outlined,
                        onChanged: (_) => _calculateSGPA(),
                      ),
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

  Widget _buildModernInput({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required Function(String) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.4),
            fontSize: 9,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.02),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: Colors.purpleAccent.withValues(alpha: 0.5),
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  onChanged: onChanged,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: hint,
                    hintStyle: TextStyle(
                      color: Colors.white.withValues(alpha: 0.1),
                      fontSize: 14,
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class CGPACalculator extends StatefulWidget {
  final TextEditingController userName;
  final TextEditingController userUSN;
  final TextEditingController userCourse;
  final TextEditingController userSemester;
  final TextEditingController userDepartment;
  final VoidCallback onInfoChanged;

  const CGPACalculator({
    super.key,
    required this.userName,
    required this.userUSN,
    required this.userCourse,
    required this.userSemester,
    required this.userDepartment,
    required this.onInfoChanged,
  });

  @override
  State<CGPACalculator> createState() => _CGPACalculatorState();
}

class _CGPACalculatorState extends State<CGPACalculator> {
  final List<SemesterInput> _semesters = [SemesterInput(), SemesterInput()];
  double _cgpa = 0.0;
  double _percentage = 0.0;

  void _calculateCGPA() {
    double totalWeightedSGPA = 0;
    double totalCredits = 0;
    for (var sem in _semesters) {
      double sgpa = double.tryParse(sem.sgpaController.text) ?? 0;
      double credits = double.tryParse(sem.creditController.text) ?? 0;
      totalWeightedSGPA += (sgpa * credits);
      totalCredits += credits;
    }
    setState(() {
      _cgpa = totalCredits > 0 ? totalWeightedSGPA / totalCredits : 0.0;
      _percentage = _cgpa > 0 ? (_cgpa - 0.75) * 10 : 0.0;
      if (_percentage < 0) _percentage = 0;
    });
  }

  Future<void> _downloadReport() async {
    final List<Map<String, String>> data = _semesters
        .asMap()
        .entries
        .map(
          (e) => {
            'semester': 'Semester ${e.key + 1}',
            'sgpa': e.value.sgpaController.text.isEmpty
                ? '0'
                : e.value.sgpaController.text,
            'credits': e.value.creditController.text.isEmpty
                ? '0'
                : e.value.creditController.text,
          },
        )
        .toList();

    await PdfGenerator.generateResultPdf(
      title: 'CGPA Cumulative Record',
      studentName: widget.userName.text,
      studentUSN: widget.userUSN.text,
      studentCourse: widget.userCourse.text,
      studentSemester: widget.userSemester.text,
      studentDepartment: widget.userDepartment.text,
      resultValue: _cgpa.toStringAsFixed(2),
      data: data,
      isSGPA: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildUserInfoSection(
            widget.userName,
            widget.userUSN,
            widget.userCourse,
            widget.userSemester,
            widget.userDepartment,
            widget.onInfoChanged,
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'CUMULATIVE PROGRESS',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.blueAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.blueAccent.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  '${_semesters.length} Semesters',
                  style: const TextStyle(
                    color: Colors.blueAccent,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ..._semesters.asMap().entries.map(
            (entry) => _buildSemesterCard(entry.key),
          ),
          const SizedBox(height: 12),
          _buildAddButton(
            label: 'Add New Semester',
            icon: Icons.history_edu_rounded,
            color: Colors.blueAccent,
            onTap: () => setState(() => _semesters.add(SemesterInput())),
          ),
          const SizedBox(height: 32),
          _ResultSection(
            label: 'Cumulative CGPA',
            value: _cgpa.toStringAsFixed(2),
            color: Colors.blueAccent,
          ),
          const SizedBox(height: 16),
          _ResultSection(
            label: 'VTU Percentage',
            value: '${_percentage.toStringAsFixed(2)}%',
            color: Colors.greenAccent,
            subtitle: '* Formula: (CGPA - 0.75) × 10',
          ),
          const SizedBox(height: 20),
          _buildDownloadBtn(context, 'CGPA Summary', _downloadReport),
        ],
      ),
    );
  }

  Widget _buildSemesterCard(int index) {
    final sem = _semesters[index];
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + (index * 100)),
      curve: Curves.easeOutBack,
      builder: (context, value, child) => Transform.scale(
        scale: 0.8 + (0.2 * value),
        child: Opacity(opacity: value.clamp(0.0, 1.0), child: child),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: GlassCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.blueAccent,
                        Colors.cyanAccent.withValues(alpha: 0.6),
                      ],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blueAccent.withValues(alpha: 0.3),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      'S${index + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SGPA',
                        style: TextStyle(
                          color: Colors.white38,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      TextField(
                        controller: sem.sgpaController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => _calculateCGPA(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText: '0.00',
                          hintStyle: TextStyle(
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CREDITS',
                        style: TextStyle(
                          color: Colors.white38,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      TextField(
                        controller: sem.creditController,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _calculateCGPA(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText: '0',
                          hintStyle: TextStyle(
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_semesters.length > 1)
                  IconButton(
                    onPressed: () {
                      setState(() => _semesters.removeAt(index));
                      _calculateCGPA();
                    },
                    icon: Icon(
                      Icons.close_rounded,
                      color: Colors.white.withValues(alpha: 0.3),
                      size: 20,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _buildUserInfoSection(
  TextEditingController name,
  TextEditingController usn,
  TextEditingController course,
  TextEditingController semester,
  TextEditingController department,
  VoidCallback onInfoChanged,
) {
  return GlassCard(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.person_outline_rounded,
                color: Colors.greenAccent.withValues(alpha: 0.6),
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'STUDENT PROFILE',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildModernInputBasic(
            controller: name,
            label: 'Full Name',
            hint: 'John Doe',
            onChanged: (_) => onInfoChanged(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildModernInputBasic(
                  controller: usn,
                  label: 'USN',
                  hint: '1RV22CS001',
                  onChanged: (_) => onInfoChanged(),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildModernInputBasic(
                  controller: course,
                  label: 'Course',
                  hint: 'B.E. (CSE)',
                  onChanged: (_) => onInfoChanged(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildModernInputBasic(
                  controller: semester,
                  label: 'Semester',
                  hint: '4th',
                  onChanged: (_) => onInfoChanged(),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildModernInputBasic(
                  controller: department,
                  label: 'Department',
                  hint: 'AI & ML',
                  onChanged: (_) => onInfoChanged(),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Widget _buildModernInputBasic({
  required TextEditingController controller,
  required String label,
  required String hint,
  required Function(String) onChanged,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label.toUpperCase(),
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.3),
          fontSize: 8,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
      const SizedBox(height: 4),
      TextField(
        controller: controller,
        onChanged: onChanged,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          isDense: true,
          hintText: hint,
          hintStyle: TextStyle(
            color: Colors.white.withValues(alpha: 0.05),
            fontSize: 14,
          ),
          border: InputBorder.none,
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.greenAccent, width: 1),
          ),
        ),
      ),
    ],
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
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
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
            Colors.greenAccent.withValues(alpha: 0.3),
            Colors.blueAccent.withValues(alpha: 0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.greenAccent.withValues(alpha: 0.1),
            blurRadius: 12,
          ),
        ],
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.description_rounded, color: Colors.greenAccent, size: 20),
          SizedBox(width: 10),
          Text(
            'DOWNLOAD MARKS CARD',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _buildAddButton({
  required String label,
  required IconData icon,
  required Color color,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          style: BorderStyle.solid,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 14,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    ),
  );
}

class _ResultSection extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final String? subtitle;
  const _ResultSection({
    required this.label,
    required this.value,
    required this.color,
    this.subtitle,
  });
  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            Text(
              label.toUpperCase(),
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 12),
            ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                colors: [color, color.withValues(alpha: 0.7), Colors.white],
              ).createShader(bounds),
              child: Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 56,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'PlayfairDisplay',
                ),
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 10,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SubjectInput {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController creditController = TextEditingController();
  final TextEditingController marksController = TextEditingController();
}

class SemesterInput {
  final TextEditingController sgpaController = TextEditingController();
  final TextEditingController creditController = TextEditingController();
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
