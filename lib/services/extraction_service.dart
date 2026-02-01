import 'package:conference_prospector/models/company.dart';
import 'package:html/parser.dart' as parser;
import 'package:http/http.dart' as http;

class ExtractionService {
  
  /// Extracts a list of companies from a given URL.
  /// returns a List of [Company] objects.
  Future<List<Company>> extractFromUrl(String url) async {
    try {
      if (!url.startsWith('http')) {
        url = 'https://$url';
      }
      
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode != 200) {
        throw Exception('Failed to load page: ${response.statusCode}');
      }

      var document = parser.parse(response.body);

      // Heuristic 1: Look for list items (li)
      // This is a very basic heuristic. Real-world scraping is much harder.
      // We'll collect all LI text, and maybe H3/H4 tags which often hold headers.
      // To filter out navigation and junk, we might look for simple text length limits.
      
      final Set<String> potentialNames = {};

      // 1. Check all list items
      var listItems = document.querySelectorAll('li, h3, h4, .sponsor-name, .logo-title, .company-name');
      
      for (var item in listItems) {
        String text = item.text.trim();
        // Heuristic: Company names usually aren't sentences long, but aren't 1 char.
        if (text.length > 2 && text.length < 50 && !text.contains('\n')) {
          potentialNames.add(text);
        }
      }
      
      // If we found nothing specific, maybe just grab all paragraphs? No that's too noisy.
      
      return potentialNames.map((name) => Company.fromName(name)).toList();
      
    } catch (e) {
      throw Exception('Error scraping URL: $e');
    }
  }

  /// Processes raw text (from Paste or OCR) into unique Companies
  List<Company> extractFromText(String text) {
     final List<String> lines = text.split('\n');
    
    // Simple deduplication using a Set
    final Set<String> uniqueNames = {};

    for (var line in lines) {
      String clean = line.trim();
      if (clean.isNotEmpty && clean.length > 2) {
        uniqueNames.add(clean);
      }
    }

    return uniqueNames.map((name) => Company.fromName(name)).toList();
  }
}
