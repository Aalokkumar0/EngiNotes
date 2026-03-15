import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import '../widgets/glass_card.dart';
import '../core/firebase_storage_helper.dart';

class UploadNotesScreen extends StatefulWidget {
  const UploadNotesScreen({super.key});

  @override
  State<UploadNotesScreen> createState() => _UploadNotesScreenState();
}

class _UploadNotesScreenState extends State<UploadNotesScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late Animation<double> _fadeAnimation;

  // Staggered animations for form elements
  late List<Animation<Offset>> _slideAnimations;

  String? selectedDept;
  String? selectedSemester;
  String? selectedScheme;
  String? selectedYear;
  String? selectedFileName;
  PlatformFile? pickedFile;
  bool _isUploading = false;

  final TextEditingController _subjectNameController = TextEditingController();
  final TextEditingController _subjectCodeController = TextEditingController();
  final TextEditingController _videoUrlController = TextEditingController();

  final List<String> departments = [
    'CSE',
    'ECE',
    'ISE',
    'ME',
    'CE',
    'EEE',
    'AIML',
    'DS',
  ];
  final List<String> semesters = ['1', '2', '3', '4', '5', '6', '7', '8'];
  final List<String> schemes = ['2018', '2021', '2022', '2024'];
  final List<String> academicYears = [
    '1st Year',
    '2nd Year',
    '3rd Year',
    '4th Year',
  ];

  final User? user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
    );

    _slideAnimations = List.generate(6, (index) {
      double start = 0.2 + (index * 0.1);
      double end = start + 0.4;
      return Tween<Offset>(
        begin: const Offset(0, 0.3),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _mainController,
          curve: Interval(
            start,
            end > 1.0 ? 1.0 : end,
            curve: Curves.easeOutBack,
          ),
        ),
      );
    });

    _mainController.forward();
  }

  @override
  void dispose() {
    _mainController.dispose();
    _subjectNameController.dispose();
    _subjectCodeController.dispose();
    _videoUrlController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null) {
        setState(() {
          pickedFile = result.files.first;
          selectedFileName = pickedFile!.name;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error picking file: $e')));
      }
    }
  }

  Future<void> _uploadNotes() async {
    if (pickedFile == null ||
        selectedDept == null ||
        selectedSemester == null ||
        selectedScheme == null ||
        selectedYear == null ||
        _subjectNameController.text.trim().isEmpty ||
        _subjectCodeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please fill all the document details and select a PDF.',
          ),
        ),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      // 1. Get current user's name from Firestore (with safety check)
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user?.uid)
          .get();
      final uploaderName = userDoc.exists
          ? (userDoc.data()?['name'] ?? 'Student')
          : 'Student';

      // 2. Upload to Firebase Storage
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${pickedFile!.name}';
      final storagePath = 'notes/$selectedDept/$selectedSemester/$fileName';

      final downloadUrl = await FirebaseStorageHelper.uploadFile(
        path: storagePath,
        file: pickedFile!,
      );

      // 3. Save metadata to Firestore
      await FirebaseFirestore.instance.collection('notes').add({
        'title': _subjectNameController.text.trim(),
        'subjectCode': _subjectCodeController.text.trim(),
        'videoUrl': _videoUrlController.text.trim(),
        'department': selectedDept,
        'semester': selectedSemester,
        'scheme': selectedScheme,
        'year': selectedYear,
        'pdfUrl': downloadUrl,
        'storagePath': storagePath, // Store path for easy deletion later
        'uploaderUid': user?.uid,
        'uploaderName': uploaderName,
        'uploadDate': FieldValue.serverTimestamp(),
        'fileName': pickedFile!.name,
        'size': pickedFile!.size,
        'downloads': 0,
        'isApproved': true, // Auto-approve for now
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notes published successfully! 🎉'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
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
              color: Colors.blueAccent.withValues(alpha: 0.1),
              size: 300,
            ),
          ),
          Positioned(
            bottom: -50,
            left: -50,
            child: _CircleBlur(
              color: Colors.purpleAccent.withValues(alpha: 0.08),
              size: 250,
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SlideTransition(
                          position: _slideAnimations[0],
                          child: FadeTransition(
                            opacity: _fadeAnimation,
                            child: _buildUploadArea(),
                          ),
                        ),
                        const SizedBox(height: 32),
                        _buildAnimatedFormSection(),
                        const SizedBox(height: 24),
                        SlideTransition(
                          position: _slideAnimations[5],
                          child: FadeTransition(
                            opacity: _fadeAnimation,
                            child: _buildUploaderInfo(),
                          ),
                        ),
                        const SizedBox(height: 40),
                        _buildSubmitButton(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isUploading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.blueAccent),
                    SizedBox(height: 16),
                    Text(
                      'Publishing your notes to Cloud...',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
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
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Upload Notes',
                style: TextStyle(
                  fontFamily: 'PlayfairDisplay',
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                'Contribute to the community',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUploadArea() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: selectedFileName != null
            ? [
                BoxShadow(
                  color: Colors.greenAccent.withValues(alpha: 0.1),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ]
            : [],
      ),
      child: GlassCard(
        onTap: _isUploading ? null : _pickFile,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(seconds: 1),
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: selectedFileName != null
                        ? 1.0 + (0.05 * value)
                        : 1.0,
                    child: child,
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color:
                        (selectedFileName != null
                                ? Colors.greenAccent
                                : Colors.blueAccent)
                            .withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color:
                          (selectedFileName != null
                                  ? Colors.greenAccent
                                  : Colors.blueAccent)
                              .withValues(alpha: 0.2),
                    ),
                  ),
                  child: Icon(
                    selectedFileName != null
                        ? Icons.check_circle_outline_rounded
                        : Icons.cloud_upload_outlined,
                    color: selectedFileName != null
                        ? Colors.greenAccent
                        : Colors.blueAccent,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                selectedFileName ?? 'Select PDF Document',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                selectedFileName != null
                    ? 'Tap to change file'
                    : 'Max file size: 20MB',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedFormSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeTransition(
          opacity: _fadeAnimation,
          child: Text(
            'DOCUMENT DETAILS',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.4),
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ),
        const SizedBox(height: 20),
        SlideTransition(
          position: _slideAnimations[1],
          child: Row(
            children: [
              Expanded(
                child: _buildInputField(
                  controller: _subjectNameController,
                  label: 'Subject Name',
                  hint: 'e.g. Operating Systems',
                  icon: Icons.book_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInputField(
                  controller: _subjectCodeController,
                  label: 'Subject Code',
                  hint: 'e.g. 21CS44',
                  icon: Icons.qr_code_rounded,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SlideTransition(
          position: _slideAnimations[2],
          child: Row(
            children: [
              Expanded(
                child: _buildAttractiveDropdown(
                  label: 'Department',
                  value: selectedDept,
                  items: departments,
                  onChanged: (val) => setState(() => selectedDept = val),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildAttractiveDropdown(
                  label: 'Semester',
                  value: selectedSemester,
                  items: semesters,
                  onChanged: (val) => setState(() => selectedSemester = val),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SlideTransition(
          position: _slideAnimations[3],
          child: Row(
            children: [
              Expanded(
                child: _buildAttractiveDropdown(
                  label: 'Scheme',
                  value: selectedScheme,
                  items: schemes,
                  onChanged: (val) => setState(() => selectedScheme = val),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildAttractiveDropdown(
                  label: 'Year',
                  value: selectedYear,
                  items: academicYears,
                  onChanged: (val) => setState(() => selectedYear = val),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SlideTransition(
          position: _slideAnimations[4],
          child: _buildInputField(
            controller: _videoUrlController,
            label: 'Reference Video URL (Optional)',
            hint: 'YouTube Link',
            icon: Icons.video_library_rounded,
          ),
        ),
      ],
    );
  }

  Widget _buildUploaderInfo() {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user?.uid)
          .snapshots(),
      builder: (context, snapshot) {
        final name = snapshot.data?.get('name') ?? 'Student';
        final photoUrl = snapshot.data?.get('photoUrl');

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CREDIT TO UPLOADER',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.blueAccent.withValues(alpha: 0.1),
                    backgroundImage:
                        (photoUrl != null && photoUrl.toString().isNotEmpty)
                        ? NetworkImage(photoUrl)
                        : null,
                    child: (photoUrl == null || photoUrl.toString().isEmpty)
                        ? const Icon(
                            Icons.person_rounded,
                            color: Colors.blueAccent,
                            size: 18,
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          'Your name will be visible as the contributor.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.4),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.verified_user_rounded,
                    color: Colors.blueAccent,
                    size: 16,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return Focus(
      child: Builder(
        builder: (context) {
          final bool isFocused = Focus.of(context).hasFocus;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              boxShadow: isFocused
                  ? [
                      BoxShadow(
                        color: Colors.blueAccent.withValues(alpha: 0.2),
                        blurRadius: 15,
                        spreadRadius: 2,
                      ),
                    ]
                  : [],
            ),
            child: GlassCard(
              child: Row(
                children: [
                  AnimatedScale(
                    scale: isFocused ? 1.2 : 1.0,
                    duration: const Duration(milliseconds: 300),
                    child: Icon(
                      icon,
                      color: isFocused
                          ? Colors.blueAccent
                          : Colors.blueAccent.withValues(alpha: 0.5),
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      enabled: !_isUploading,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        labelText: label,
                        labelStyle: TextStyle(
                          color: isFocused
                              ? Colors.blueAccent
                              : Colors.white.withValues(alpha: 0.3),
                          fontSize: 10,
                        ),
                        hintText: hint,
                        hintStyle: TextStyle(
                          color: Colors.white.withValues(alpha: 0.1),
                          fontSize: 12,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAttractiveDropdown({
    required String label,
    String? value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return GlassCard(
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.3),
              fontSize: 11,
            ),
          ),
          dropdownColor: const Color(0xFF1C1C1E),
          icon: const Icon(
            Icons.expand_more_rounded,
            color: Colors.blueAccent,
            size: 18,
          ),
          isExpanded: true,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          borderRadius: BorderRadius.circular(16),
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(item),
              ),
            );
          }).toList(),
          onChanged: _isUploading ? null : onChanged,
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SlideTransition(
      position: _slideAnimations[5],
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Colors.blueAccent, Colors.purpleAccent],
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.blueAccent.withValues(alpha: 0.3),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: _isUploading ? null : _uploadNotes,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: _isUploading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'Publish Notes',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      letterSpacing: 1,
                    ),
                  ),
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
