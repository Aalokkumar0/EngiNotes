import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'dashboard_screen.dart';
import '../core/page_transition.dart';
import '../widgets/glass_card.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final birthdateController = TextEditingController();
  final phoneController = TextEditingController();
  final otpController = TextEditingController();

  bool isLoading = false;
  bool isSignUp = false;
  bool isPhoneLogin = false;
  bool showOTP = false;
  bool _obscurePassword = true;
  String verificationId = "";
  String? selectedDepartment;

  // Timer variables
  Timer? _timer;
  int _timerSeconds = 60;
  bool _canResend = false;

  late AnimationController _contentController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final List<String> departments = [
    'Computer Engineering',
    'Mechanical Engineering',
    'Civil Engineering',
    'Electrical Engineering',
    'Chemical Engineering',
    'IT Engineering',
  ];

  @override
  void initState() {
    super.initState();
    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _contentController,
      curve: Curves.easeIn,
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _contentController,
            curve: Curves.easeOutBack,
          ),
        );

    _contentController.forward();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _contentController.dispose();
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    birthdateController.dispose();
    phoneController.dispose();
    otpController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() {
      _timerSeconds = 60;
      _canResend = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timerSeconds == 0) {
        setState(() {
          _canResend = true;
          timer.cancel();
        });
      } else {
        setState(() {
          _timerSeconds--;
        });
      }
    });
  }

  void _clearInputs() {
    emailController.clear();
    passwordController.clear();
    nameController.clear();
    birthdateController.clear();
    phoneController.clear();
    otpController.clear();
    selectedDepartment = null;
    _contentController.reset();
    _contentController.forward();
  }

  void _showSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.greenAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  bool _isValidDate(String input) {
    final dateRegex = RegExp(
      r"^(0[1-9]|[12][0-9]|3[01])/(0[1-9]|1[0-2])/\d{4}$",
    );
    return dateRegex.hasMatch(input);
  }

  Future<void> saveUserToFirestore(
    User user, {
    String? name,
    bool isInitial = false,
  }) async {
    try {
      final userDoc = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid);
      final docSnapshot = await userDoc.get();
      final existingData = docSnapshot.data();

      final Map<String, dynamic> userData = {
        'uid': user.uid,
        'email': user.email,
        'phoneNumber': user.phoneNumber,
        'name': (name != null && name.isNotEmpty)
            ? name
            : (existingData?['name'] ?? user.displayName ?? 'New Student'),
        'birthdate': birthdateController.text.isNotEmpty
            ? birthdateController.text
            : (existingData?['birthdate'] ?? 'Not set'),
        'department':
            selectedDepartment ?? (existingData?['department'] ?? 'Not set'),
        'photoUrl': user.photoURL ?? (existingData?['photoUrl']),
        'lastLogin': FieldValue.serverTimestamp(),
      };

      if (!docSnapshot.exists) {
        userData['createdAt'] = FieldValue.serverTimestamp();
        await userDoc.set(userData);
      } else {
        await userDoc.update(userData);
      }
    } catch (e) {
      debugPrint('Firestore Error: $e');
    }
  }

  Future<void> _checkProfileAndNavigate(User user) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!doc.exists) {
        if (!mounted) return;
        setState(() => isLoading = false);
        await _showAdditionalInfoDialog(user);
        return;
      }

      final data = doc.data()!;
      bool isMissingInfo =
          data['department'] == 'Not set' ||
          data['birthdate'] == 'Not set' ||
          data['name'] == 'New Student';

      if (isMissingInfo) {
        if (!mounted) return;
        setState(() => isLoading = false);
        await _showAdditionalInfoDialog(user);
      } else {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          FadePageRoute(page: const DashboardScreen()),
        );
      }
    } catch (e) {
      _showSnackBar('Error checking profile: $e');
    }
  }

  Future<void> _showAdditionalInfoDialog(User user) async {
    if (nameController.text.isEmpty && user.displayName != null) {
      nameController.text = user.displayName!;
    }

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1A1A1A),
              insetPadding: const EdgeInsets.symmetric(horizontal: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: const Text(
                'Complete Your Profile',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'PlayfairDisplay',
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: MediaQuery.of(context).size.width,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildDialogField(
                        nameController,
                        'Full Name',
                        Icons.person_outline,
                      ),
                      const SizedBox(height: 16),
                      _buildDialogField(
                        birthdateController,
                        'Birthdate (DD/MM/YYYY)',
                        Icons.cake_outlined,
                        isDate: true,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: selectedDepartment,
                        dropdownColor: const Color(0xFF1A1A1A),
                        style: const TextStyle(color: Colors.white),
                        hint: Text(
                          'Select Department',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                        ),
                        decoration: InputDecoration(
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: Colors.greenAccent.withValues(alpha: 0.3),
                            ),
                          ),
                          prefixIcon: const Icon(
                            Icons.school_outlined,
                            color: Colors.greenAccent,
                          ),
                        ),
                        items: departments
                            .map(
                              (dept) => DropdownMenuItem(
                                value: dept,
                                child: Text(
                                  dept,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setDialogState(() => selectedDepartment = val),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    String dob = birthdateController.text.trim();
                    if (dob.isEmpty ||
                        selectedDepartment == null ||
                        nameController.text.isEmpty) {
                      _showSnackBar('Please fill all fields');
                      return;
                    }

                    if (!_isValidDate(dob)) {
                      _showSnackBar('Use format DD/MM/YYYY (e.g. 12/05/2003)');
                      return;
                    }

                    await saveUserToFirestore(
                      user,
                      name: nameController.text,
                      isInitial: true,
                    );
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    Navigator.pushReplacement(
                      context,
                      FadePageRoute(page: const DashboardScreen()),
                    );
                  },
                  child: const Text(
                    'SAVE',
                    style: TextStyle(
                      color: Colors.greenAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildDialogField(
    TextEditingController controller,
    String hint,
    IconData icon, {
    bool isDate = false,
  }) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      keyboardType: isDate ? TextInputType.number : TextInputType.text,
      inputFormatters: isDate ? [DateInputFormatter()] : null,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: Colors.greenAccent.withValues(alpha: 0.3),
          ),
        ),
        prefixIcon: Icon(icon, color: Colors.greenAccent),
      ),
    );
  }

  Future<void> signInWithGoogle() async {
    setState(() => isLoading = true);
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        clientId: kIsWeb
            ? '527768532790-eedevsso0em27b3m81ciighhts8s9k1o.apps.googleusercontent.com'
            : null,
      );
      await googleSignIn.signOut();
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        setState(() => isLoading = false);
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );
      if (userCredential.user != null) {
        await saveUserToFirestore(userCredential.user!);
        await _checkProfileAndNavigate(userCredential.user!);
      }
    } catch (e) {
      _showSnackBar('Google Sign-In Error');
      debugPrint('Google Error: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> sendOTP() async {
    String number = phoneController.text.trim();
    if (number.length != 10) {
      _showSnackBar('Enter a valid 10-digit number');
      return;
    }

    setState(() => isLoading = true);

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: "+91$number",
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          final userCredential = await FirebaseAuth.instance
              .signInWithCredential(credential);
          if (userCredential.user != null) {
            await saveUserToFirestore(userCredential.user!);
            await _checkProfileAndNavigate(userCredential.user!);
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          setState(() => isLoading = false);
          debugPrint("Phone Auth Error: ${e.code} - ${e.message}");
          if (e.code == 'invalid-phone-number') {
            _showSnackBar('The provided phone number is not valid.');
          } else if (e.code == 'too-many-requests') {
            _showSnackBar('Too many attempts. Try again later.');
          } else {
            _showSnackBar(e.message ?? 'Verification failed');
          }
        },
        codeSent: (String verId, int? resendToken) {
          setState(() {
            verificationId = verId;
            showOTP = true;
            isLoading = false;
          });
          _startTimer();
          _showSnackBar('OTP Sent to +91$number', isError: false);
        },
        codeAutoRetrievalTimeout: (String verId) {
          if (mounted) verificationId = verId;
        },
      );
    } catch (e) {
      setState(() => isLoading = false);
      _showSnackBar('An unexpected error occurred.');
      debugPrint("sendOTP Error: $e");
    }
  }

  Future<void> verifyOTP() async {
    String otp = otpController.text.trim();
    if (otp.length != 6) {
      _showSnackBar('Enter a valid 6-digit OTP');
      return;
    }

    setState(() => isLoading = true);

    try {
      final AuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );

      if (userCredential.user != null) {
        await saveUserToFirestore(userCredential.user!);
        await _checkProfileAndNavigate(userCredential.user!);
      }
    } on FirebaseAuthException catch (e) {
      setState(() => isLoading = false);
      if (e.code == 'invalid-verification-code') {
        _showSnackBar('Invalid OTP code. Please try again.');
      } else if (e.code == 'session-expired') {
        _showSnackBar('OTP expired. Please resend code.');
        setState(() => showOTP = false);
      } else {
        _showSnackBar(e.message ?? 'Authentication failed');
      }
    } catch (e) {
      setState(() => isLoading = false);
      _showSnackBar('Failed to verify OTP');
      debugPrint("verifyOTP Error: $e");
    }
  }

  Future<void> handleEmailAuth() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showSnackBar('Fill all fields');
      return;
    }

    setState(() => isLoading = true);
    try {
      if (isSignUp) {
        if (birthdateController.text.isEmpty ||
            selectedDepartment == null ||
            nameController.text.isEmpty) {
          _showSnackBar('Please complete all profile details');
          setState(() => isLoading = false);
          return;
        }
        if (!_isValidDate(birthdateController.text)) {
          _showSnackBar('Invalid birthdate format (DD/MM/YYYY)');
          setState(() => isLoading = false);
          return;
        }
        final userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: email, password: password);
        if (userCredential.user != null) {
          await saveUserToFirestore(
            userCredential.user!,
            name: nameController.text,
            isInitial: true,
          );
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            FadePageRoute(page: const DashboardScreen()),
          );
        }
      } else {
        final userCredential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(email: email, password: password);
        if (userCredential.user != null) {
          await saveUserToFirestore(userCredential.user!);
          await _checkProfileAndNavigate(userCredential.user!);
        }
      }
    } on FirebaseAuthException catch (e) {
      _showSnackBar(e.message ?? 'Authentication failed');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _resetPassword() async {
    if (emailController.text.isEmpty) {
      _showSnackBar('Enter your email first');
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: emailController.text.trim(),
      );
      _showSnackBar('Password reset link sent', isError: false);
    } catch (e) {
      _showSnackBar('Error: $e');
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
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      children: [
                        const Icon(
                          Icons.auto_stories_rounded,
                          size: 90,
                          color: Colors.greenAccent,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'EngiNotes',
                          style: TextStyle(
                            fontFamily: 'PlayfairDisplay',
                            fontSize: 42,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 1.5,
                          ),
                        ),
                        Text(
                          isPhoneLogin
                              ? (showOTP ? 'Verification' : 'Quick Access')
                              : (isSignUp ? 'Create Account' : 'Welcome Back'),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 16,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 48),

                        GlassCard(
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              children: [
                                if (isSignUp && !isPhoneLogin) ...[
                                  _buildInputField(
                                    nameController,
                                    'Full Name',
                                    Icons.person_outline,
                                  ),
                                  _buildDivider(),
                                  _buildInputField(
                                    birthdateController,
                                    'Birthdate (DD/MM/YYYY)',
                                    Icons.cake_outlined,
                                    isDate: true,
                                  ),
                                  _buildDivider(),
                                  _buildDeptDropdown(),
                                  _buildDivider(),
                                ],
                                if (!showOTP)
                                  _buildInputField(
                                    isPhoneLogin
                                        ? phoneController
                                        : emailController,
                                    isPhoneLogin
                                        ? 'Phone Number'
                                        : 'Email Address',
                                    isPhoneLogin
                                        ? Icons.phone_iphone_rounded
                                        : Icons.alternate_email_rounded,
                                    isPhone: isPhoneLogin,
                                  ),
                                if (!isPhoneLogin || showOTP) ...[
                                  if (!showOTP) _buildDivider(),
                                  _buildInputField(
                                    isPhoneLogin
                                        ? otpController
                                        : passwordController,
                                    isPhoneLogin ? 'Enter OTP' : 'Password',
                                    isPhoneLogin
                                        ? Icons.lock_clock_outlined
                                        : Icons.lock_outline_rounded,
                                    isPassword: !isPhoneLogin,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),

                        if (!isSignUp && !isPhoneLogin)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _resetPassword,
                              child: Text(
                                'Forgot Password?',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.3),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),

                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 60,
                          child: ElevatedButton(
                            onPressed: isLoading
                                ? null
                                : (isPhoneLogin
                                      ? (showOTP ? verifyOTP : sendOTP)
                                      : handleEmailAuth),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.greenAccent,
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                              elevation: 0,
                            ),
                            child: isLoading
                                ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.black,
                                      strokeWidth: 3,
                                    ),
                                  )
                                : Text(
                                    isPhoneLogin
                                        ? (showOTP ? 'VERIFY' : 'SEND CODE')
                                        : (isSignUp ? 'REGISTER' : 'LOG IN'),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                          ),
                        ),

                        if (isPhoneLogin && showOTP) ...[
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _canResend
                                    ? "Didn't receive OTP? "
                                    : "Resend OTP in ",
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.5),
                                  fontSize: 13,
                                ),
                              ),
                              if (!_canResend)
                                Text(
                                  "00:$_timerSeconds",
                                  style: const TextStyle(
                                    color: Colors.greenAccent,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                )
                              else
                                TextButton(
                                  onPressed: isLoading ? null : sendOTP,
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: const Size(50, 30),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text(
                                    'Resend',
                                    style: TextStyle(
                                      color: Colors.greenAccent,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],

                        const SizedBox(height: 32),
                        Row(
                          children: [
                            Expanded(
                              child: Divider(
                                color: Colors.white.withValues(alpha: 0.1),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Text(
                                'OR CONTINUE WITH',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  fontSize: 10,
                                  letterSpacing: 2,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Divider(
                                color: Colors.white.withValues(alpha: 0.1),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _socialBtn(
                              Icons.g_mobiledata_rounded,
                              signInWithGoogle,
                            ),
                            const SizedBox(width: 20),
                            _socialBtn(
                              isPhoneLogin
                                  ? Icons.email_outlined
                                  : Icons.phone_iphone_rounded,
                              () => setState(() {
                                isPhoneLogin = !isPhoneLogin;
                                showOTP = false;
                                _clearInputs();
                              }),
                            ),
                          ],
                        ),

                        const SizedBox(height: 40),
                        TextButton(
                          onPressed: () => setState(() {
                            isSignUp = !isSignUp;
                            isPhoneLogin = false;
                            showOTP = false;
                            _clearInputs();
                          }),
                          child: RichText(
                            text: TextSpan(
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.5),
                                fontSize: 14,
                              ),
                              children: [
                                TextSpan(
                                  text: isSignUp
                                      ? 'Already have an account? '
                                      : "Don't have an account? ",
                                ),
                                TextSpan(
                                  text: isSignUp ? 'Login' : 'Sign Up',
                                  style: const TextStyle(
                                    color: Colors.greenAccent,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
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
        ],
      ),
    );
  }

  Widget _buildInputField(
    TextEditingController controller,
    String hint,
    IconData icon, {
    bool isPassword = false,
    bool isPhone = false,
    bool isDate = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword && _obscurePassword,
      style: const TextStyle(color: Colors.white),
      keyboardType: isPhone
          ? TextInputType.phone
          : (isDate ? TextInputType.number : TextInputType.text),
      inputFormatters: isPhone
          ? [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ]
          : (isDate ? [DateInputFormatter()] : null),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
        prefixIcon: Icon(icon, color: Colors.greenAccent, size: 22),
        prefixText: isPhone && !isPassword ? "+91 " : null,
        prefixStyle: const TextStyle(
          color: Colors.greenAccent,
          fontWeight: FontWeight.bold,
        ),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.white24,
                  size: 20,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              )
            : null,
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
      ),
    );
  }

  Widget _buildDeptDropdown() {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: selectedDepartment,
      dropdownColor: const Color(0xFF1A1A1A),
      style: const TextStyle(color: Colors.white),
      decoration: const InputDecoration(
        border: InputBorder.none,
        prefixIcon: Icon(
          Icons.school_outlined,
          color: Colors.greenAccent,
          size: 22,
        ),
      ),
      hint: Text(
        'Select Department',
        style: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
      ),
      items: departments
          .map(
            (dept) => DropdownMenuItem(
              value: dept,
              child: Text(dept, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: (val) => setState(() => selectedDepartment = val),
    );
  }

  Widget _buildDivider() =>
      Divider(color: Colors.white.withValues(alpha: 0.05), height: 1);

  Widget _socialBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Icon(icon, color: Colors.white, size: 32),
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

class DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;

    if (text.length < oldValue.text.length) {
      return newValue;
    }

    if (text.length > 10) {
      return oldValue;
    }

    var newText = text;
    if (text.length == 2 || text.length == 5) {
      newText = '$text/';
    }

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
