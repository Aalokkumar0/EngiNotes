import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/glass_card.dart';

class AboutAppScreen extends StatefulWidget {
  const AboutAppScreen({super.key});

  @override
  State<AboutAppScreen> createState() => _AboutAppScreenState();
}

class _AboutAppScreenState extends State<AboutAppScreen> with TickerProviderStateMixin {
  late AnimationController _mainController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.0, 0.8, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _mainController, curve: const Interval(0.0, 0.8, curve: Curves.easeOutBack)),
    );

    _mainController.forward();
  }

  @override
  void dispose() {
    _mainController.dispose();
    super.dispose();
  }

  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch $urlString')),
        );
      }
    }
  }

  Future<void> _sendEmail() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'aalok0601@gmail.com',
      query: 'subject=Feedback for EngiNotes',
    );
    if (!await launchUrl(emailLaunchUri)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open email client')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned(top: -100, right: -50, child: _CircleBlur(color: Colors.greenAccent.withValues(alpha: 0.1), size: 300)),
          Positioned(bottom: -50, left: -50, child: _CircleBlur(color: Colors.blueAccent.withValues(alpha: 0.08), size: 250)),
          
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 22),
                          padding: EdgeInsets.zero,
                          alignment: Alignment.centerLeft,
                        ),
                        const SizedBox(height: 20),
                        _buildCreatorHeader(),
                        const SizedBox(height: 32),
                        _buildSectionTitle('THE MISSION'),
                        _buildMissionCard(),
                        const SizedBox(height: 32),
                        _buildSectionTitle('ROLES & EXPERTISE'),
                        _buildRoleCard(
                          Icons.terminal_rounded,
                          'Lead Developer',
                          'Aalok Kumar',
                          'Architecting the robust full-stack foundation and Firebase cloud ecosystem.',
                          Colors.greenAccent,
                        ),
                        const SizedBox(height: 16),
                        _buildRoleCard(
                          Icons.auto_awesome_mosaic_rounded,
                          'UI/UX Architect',
                          'Aalok Kumar',
                          'Crafting the signature premium glassmorphism aesthetic and smooth interactions.',
                          Colors.blueAccent,
                        ),
                        const SizedBox(height: 32),
                        _buildSectionTitle('GET IN TOUCH'),
                        _buildConnectSection(),
                        const SizedBox(height: 48),
                        const Center(
                          child: Column(
                            children: [
                              Text('EngiNotes v1.0.0', style: TextStyle(color: Colors.white24, fontSize: 10, letterSpacing: 2)),
                              SizedBox(height: 8),
                              Text('Engineered with ❤️ by Aalok Kumar', 
                                style: TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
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

  Widget _buildCreatorHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(colors: [Colors.greenAccent, Colors.blueAccent]),
                boxShadow: [
                  BoxShadow(color: Colors.greenAccent.withValues(alpha: 0.3), blurRadius: 20, spreadRadius: 2),
                ],
              ),
              child: const CircleAvatar(
                radius: 45,
                backgroundColor: Colors.black,
                backgroundImage: AssetImage('assets/icon/logo.png'),
              ),
            ),
            const SizedBox(width: 24),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Aalok Kumar', 
                    style: TextStyle(fontFamily: 'PlayfairDisplay', fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white, height: 1.1)),
                  Text('Founder & Architect', 
                    style: TextStyle(color: Colors.greenAccent, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const Text('EngiNotes', 
          style: TextStyle(fontFamily: 'PlayfairDisplay', fontSize: 48, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -1)),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 16),
      child: Text(title, 
        style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 3)),
    );
  }

  Widget _buildMissionCard() {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              'EngiNotes is born from a vision to revolutionize how engineering students access knowledge. We combine high-performance cloud technology with a premium aesthetic to create a distraction-free learning sanctuary.',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 16, height: 1.6, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 16),
            const Divider(color: Colors.white10),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.auto_awesome_rounded, color: Colors.orangeAccent.withValues(alpha: 0.6), size: 16),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text('Simplifying Engineering, Elegantly.', 
                    style: TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleCard(IconData icon, String role, String name, String desc, Color color) {
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withValues(alpha: 0.1)),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(role, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2)),
                  const SizedBox(height: 2),
                  Text(name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(desc, style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12, height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectSection() {
    return Row(
      children: [
        _socialBtn(Icons.language_rounded, 'Website', Colors.purpleAccent, () => _launchURL('https://aalokdev.netlify.app')),
        const SizedBox(width: 16),
        _socialBtn(Icons.alternate_email_rounded, 'Email', Colors.blueAccent, _sendEmail),
      ],
    );
  }

  Widget _socialBtn(IconData icon, String label, Color color, VoidCallback onTap) {
    return Expanded(
      child: GlassCard(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            children: [
              Icon(icon, color: color.withValues(alpha: 0.7), size: 24),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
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
