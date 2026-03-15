import 'package:flutter/material.dart';
import '../widgets/glass_card.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned(top: -100, right: -50, child: _CircleBlur(color: Colors.purpleAccent.withValues(alpha: 0.1), size: 300)),
          Positioned(bottom: -50, left: -50, child: _CircleBlur(color: Colors.blueAccent.withValues(alpha: 0.05), size: 250)),
          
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
                  expandedHeight: 120,
                  flexibleSpace: const FlexibleSpaceBar(
                    title: Text('App Guide', 
                      style: TextStyle(fontFamily: 'PlayfairDisplay', fontWeight: FontWeight.bold, color: Colors.white)),
                    centerTitle: true,
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(24),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildStep(
                        '1', 
                        'Select Your Scheme', 
                        'Choose between 2018, 2022, or 2025 schemes on the dashboard to see relevant notes.',
                        Icons.calendar_today_rounded
                      ),
                      _buildStep(
                        '2', 
                        'Choose Department', 
                        'Tap on "Choose Department" to browse through all available engineering branches.',
                        Icons.school_rounded
                      ),
                      _buildStep(
                        '3', 
                        'Pick a Semester', 
                        'Select your current semester to filter subjects specifically for your year.',
                        Icons.layers_rounded
                      ),
                      _buildStep(
                        '4', 
                        'Access Notes', 
                        'Click on any subject to view detailed modules and download PDF notes.',
                        Icons.menu_book_rounded
                      ),
                      _buildStep(
                        '5', 
                        'Use Bookmarks', 
                        'Tap the bookmark icon on any subject to save it to your Quick Tools for faster access later.',
                        Icons.bookmark_rounded
                      ),
                      const SizedBox(height: 40),
                      const Center(
                        child: Text(
                          'Happy Learning! 🚀',
                          style: TextStyle(color: Colors.white30, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 40),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep(String number, String title, String description, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: GlassCard(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.purpleAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: Colors.purpleAccent, size: 24),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('STEP $number', 
                      style: const TextStyle(color: Colors.purpleAccent, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2)),
                    const SizedBox(height: 4),
                    Text(title, 
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(description, 
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 13, height: 1.5)),
                  ],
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
      width: size, height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: Center(child: Container(width: size * 0.8, height: size * 0.8, decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: color, blurRadius: 100, spreadRadius: 50)]))),
    );
  }
}
