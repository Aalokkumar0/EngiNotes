import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../widgets/glass_card.dart';
import 'pdf_viewer_screen.dart';

class LaboratoryScreen extends StatefulWidget {
  const LaboratoryScreen({super.key});

  @override
  State<LaboratoryScreen> createState() => _LaboratoryScreenState();
}

class _LaboratoryScreenState extends State<LaboratoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, dynamic>> _allLabResources = [
    {'name': 'Data Structures Lab', 'dept': 'CSE', 'code': '21CSL34', 'color': Colors.greenAccent, 'pdfPath': 'assets/pdfs/dsa_notes.pdf'},
    {'name': 'Analog Electronics', 'dept': 'ECE', 'code': '21ECL32', 'color': Colors.blueAccent, 'pdfPath': 'assets/pdfs/dsa_notes.pdf'},
    {'name': 'Machine Learning Lab', 'dept': 'ISE', 'code': '21ISL67', 'color': Colors.purpleAccent, 'pdfPath': 'assets/pdfs/dsa_notes.pdf'},
    {'name': 'Chemistry Lab', 'dept': 'BS', 'code': '21CHEL12', 'color': Colors.orangeAccent, 'pdfPath': 'assets/pdfs/dsa_notes.pdf'},
    {'name': 'Design & Analysis', 'dept': 'CSE', 'code': '21CSL47', 'color': Colors.redAccent, 'pdfPath': 'assets/pdfs/dsa_notes.pdf'},
    {'name': 'Microcontroller Lab', 'dept': 'ECE', 'code': '21ECL48', 'color': Colors.tealAccent, 'pdfPath': 'assets/pdfs/dsa_notes.pdf'},
    {'name': 'Operating Systems Lab', 'dept': 'CSE', 'code': '21CSL44', 'color': Colors.cyanAccent, 'pdfPath': 'assets/pdfs/dsa_notes.pdf'},
    {'name': 'Network Lab', 'dept': 'ISE', 'code': '21ISL57', 'color': Colors.indigoAccent, 'pdfPath': 'assets/pdfs/dsa_notes.pdf'},
  ];

  List<Map<String, dynamic>> _filteredLabResources = [];

  @override
  void initState() {
    super.initState();
    _filteredLabResources = _allLabResources;
  }

  void _filterLabs(String query) {
    setState(() {
      _filteredLabResources = _allLabResources
          .where((lab) =>
              lab['name'].toLowerCase().contains(query.toLowerCase()) ||
              lab['dept'].toLowerCase().contains(query.toLowerCase()) ||
              lab['code'].toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned(top: -100, left: -50, child: _CircleBlur(color: Colors.greenAccent.withValues(alpha: 0.1), size: 300)),
          Positioned(bottom: -50, right: -50, child: _CircleBlur(color: Colors.blueAccent.withValues(alpha: 0.08), size: 250)),
          
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                _buildSearchSection(),
                Expanded(
                  child: _filteredLabResources.isEmpty 
                    ? _buildNoResults()
                    : _buildAnimatedGrid(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 24, 12),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Laboratory', 
                  style: TextStyle(fontFamily: 'PlayfairDisplay', fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white, height: 1.2)),
                Text('Manuals & Resources', 
                  style: TextStyle(color: Colors.grey, fontSize: 13, letterSpacing: 1.2, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.1))
            ),
            child: const Icon(Icons.info_outline_rounded, color: Colors.white70, size: 20),
          )
        ],
      ),
    );
  }

  Widget _buildSearchSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _filterLabs,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Search labs...',
                  hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.2)),
                  prefixIcon: Icon(Icons.search_rounded, color: Colors.white.withValues(alpha: 0.3), size: 20),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  suffixIcon: _searchController.text.isNotEmpty 
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, color: Colors.white54, size: 18),
                        onPressed: () { _searchController.clear(); _filterLabs(''); },
                      ) 
                    : null,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            height: 50,
            width: 50,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.greenAccent.withValues(alpha: 0.2), Colors.greenAccent.withValues(alpha: 0.05)]),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.2)),
            ),
            child: const Icon(Icons.tune_rounded, color: Colors.greenAccent, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedGrid() {
    return AnimationLimiter(
      child: GridView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        physics: const BouncingScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.72, // Increased height to prevent overflow
        ),
        itemCount: _filteredLabResources.length,
        itemBuilder: (context, index) {
          final lab = _filteredLabResources[index];
          return AnimationConfiguration.staggeredGrid(
            position: index,
            duration: const Duration(milliseconds: 500),
            columnCount: 2,
            child: ScaleAnimation(
              scale: 0.9,
              child: FadeInAnimation(
                child: _buildLabCard(lab),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLabCard(Map<String, dynamic> lab) {
    return GlassCard(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PdfViewerScreen(
              title: lab['name'],
              path: lab['pdfPath'],
              isFirebase: false,
            ),
          ),
        );
      },
      child: Stack(
        children: [
          Positioned(
            top: -20, right: -20,
            child: Icon(Icons.science_rounded, size: 80, color: lab['color'].withValues(alpha: 0.05)),
          ),
          Padding(
            padding: const EdgeInsets.all(12), // Reduced padding to prevent overflow
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: lab['color'].withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: lab['color'].withValues(alpha: 0.2)),
                  ),
                  child: Icon(Icons.biotech_rounded, color: lab['color'], size: 20),
                ),
                const Spacer(),
                Text(lab['dept'], style: TextStyle(color: lab['color'], fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                const SizedBox(height: 4),
                Text(lab['name'], 
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14, height: 1.2),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(lab['code'], style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 10, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.biotech_outlined, size: 80, color: Colors.white.withValues(alpha: 0.05)),
          const SizedBox(height: 16),
          Text('No lab manuals found', 
            style: TextStyle(color: Colors.white.withValues(alpha: 0.2), fontSize: 16, fontWeight: FontWeight.w500)),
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
      width: size, height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: Center(child: Container(width: size * 0.8, height: size * 0.8, decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: color, blurRadius: 100, spreadRadius: 50)]))),
    );
  }
}
