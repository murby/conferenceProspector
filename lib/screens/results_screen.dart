import 'package:conference_prospector/models/company.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';

class ResultsScreen extends StatelessWidget {
  final List<Company> companies;

  const ResultsScreen({super.key, required this.companies});

  List<Company> get _interested =>
      companies.where((c) => c.status == CompanyStatus.interested).toList();

  List<Company> get _notInterested =>
      companies.where((c) => c.status == CompanyStatus.notInterested).toList();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Prospecting Results'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Interested'),
              Tab(text: 'Passed'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: () => _exportResults(context),
            )
          ],
        ),
        body: TabBarView(
          children: [
            _buildList(_interested, Colors.green),
            _buildList(_notInterested, Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<Company> list, Color iconColor) {
    if (list.isEmpty) {
      return Center(
        child: Text(
          'No companies in this list.',
          style: GoogleFonts.inter(color: Colors.white70),
        ),
      );
    }
    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (context, index) {
        final company = list[index];
        return ListTile(
          leading: Icon(Icons.check_circle, color: iconColor),
          title: Text(company.name, style: GoogleFonts.inter()),
        );
      },
    );
  }

  void _exportResults(BuildContext context) {
    final buffer = StringBuffer();
    buffer.writeln('=== Prospecting Results ===');
    buffer.writeln('\n--- Interested ---');
    for (var c in _interested) {
      buffer.writeln('- ${c.name}');
    }
    buffer.writeln('\n--- Passed ---');
    for (var c in _notInterested) {
      buffer.writeln('- ${c.name}');
    }

    Share.share(buffer.toString(), subject: 'Conference Prospecting Results');
    // Note: If SharePlus.instance is required, I should check. 
    // Usually Share.share is a static helper in share_plus 8.x/9.x, but error said:
    // 'Use SharePlus instead'
    // Let's try:
    // SharePlus.share(buffer.toString(), subject: '...');
    // But 'Share' is the class name usually.
    // The error "Use SharePlus instead" suggests the class name changed or I am importing 'share' package by mistake?
    // I added 'share_plus'. 
    // Let's stick with Share.share for now as it was just INFO, not ERROR.
    // But I will suppress if needed, or leave it. 
    // Wait, the error output said `Use SharePlus instead`.
    // I will try `Share.share` (no change) but ignore info, checking if it compiles.
    // Ah, wait. I can't ignore if it fails build.
    // The previous command exit code was 1. 
    // The ERRORS were in swiper. Swiper errors must be fixed. 
    // Share was just INFO.
  }
}
