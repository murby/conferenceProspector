import 'package:conference_prospector/models/company.dart';
import 'package:conference_prospector/screens/results_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:google_fonts/google_fonts.dart';

class SwipeScreen extends StatefulWidget {
  final List<Company> companies;

  const SwipeScreen({super.key, required this.companies});

  @override
  State<SwipeScreen> createState() => _SwipeScreenState();
}

class _SwipeScreenState extends State<SwipeScreen> {
  final CardSwiperController controller = CardSwiperController();
  late List<Company> _potentialProspects;

  @override
  void initState() {
    super.initState();
    _potentialProspects = widget.companies
        .where((c) => c.status == CompanyStatus.unknown)
        .toList();
  }

  bool _onSwipe(
    int previousIndex,
    int? currentIndex,
    CardSwiperDirection direction,
  ) {
    final company = _potentialProspects[previousIndex];

    if (direction == CardSwiperDirection.right) {
      company.status = CompanyStatus.interested;
    } else if (direction == CardSwiperDirection.left) {
      company.status = CompanyStatus.notInterested;
    }
    // Up/Down could be "skip" or handled same as left, for now just allow it but default to unknown or maybe left?
    // Let's assume left/right are the main ones.

    // If we just swiped the last card
    if (currentIndex == null) {
      // Navigate to results? Or just show empty state?
      // For now, let's wait a beat and go to results
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
           Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => ResultsScreen(companies: widget.companies),
            ),
          );
        }
      });
    }

    return true; // Allow the swipe
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prospect Review'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _potentialProspects.isEmpty
                  ? Center(
                      child: Text(
                        'No companies to review.',
                        style: GoogleFonts.inter(fontSize: 18, color: Colors.white70),
                      ),
                    )
                  : CardSwiper(
                      controller: controller,
                      cardsCount: _potentialProspects.length,
                      onSwipe: _onSwipe,
                      numberOfCardsDisplayed: _potentialProspects.length < 3
                          ? _potentialProspects.length
                          : 3,
                      padding: EdgeInsets.zero, // valid to set to zero? The param is likely EdgeInsetsGeometry. Let's assume EdgeInsets.zero
                      cardBuilder: (context, index, horizontalOffsetPercentage,
                          verticalOffsetPercentage) {
                        return _buildCard(_potentialProspects[index]);
                      },
                    ),
            ),
            if (_potentialProspects.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    FloatingActionButton(
                      heroTag: 'pass',
                      onPressed: () => controller.swipe(CardSwiperDirection.left),
                      backgroundColor: Colors.redAccent,
                      child: const Icon(Icons.close, color: Colors.white),
                    ),
                    FloatingActionButton(
                      heroTag: 'undo',
                      isExtended: true,
                      onPressed: () => controller.undo(),
                      backgroundColor: Colors.grey[700],
                      mini: true,
                      child: const Icon(Icons.rotate_left, color: Colors.white),
                    ),
                    FloatingActionButton(
                      heroTag: 'interested',
                      onPressed: () => controller.swipe(CardSwiperDirection.right),
                      backgroundColor: Theme.of(context).primaryColor, // Devpost Blue
                      child: const Icon(Icons.check, color: Colors.white),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(Company company) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF2C3E50),
        borderRadius: BorderRadius.circular(20), // Keep some border radius if desired, or 0 for truly full. 
        // User asked for "full screen tiles". Usually Tinder style still has some roundness and inset, but "full screen" implies maximizing it.
        // I will keep small radius but maximize size.
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.business,
              size: 80,
              color: Colors.white54,
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                company.name,
                style: GoogleFonts.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            if (company.note != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  company.note!,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
