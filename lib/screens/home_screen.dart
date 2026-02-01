import 'package:conference_prospector/models/company.dart';
import 'package:conference_prospector/screens/swipe_screen.dart';
import 'package:conference_prospector/services/extraction_service.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'dart:io';

class HomeScreen extends StatelessWidget {
  final ExtractionService _extractionService = ExtractionService();

  HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Conference Prospector',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Welcome, Chief of Staff',
                style: GoogleFonts.outfit(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Load a list of companies to start prospecting.',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              ElevatedButton.icon(
                onPressed: () => _showPasteDialog(context),
                icon: const Icon(Icons.paste),
                label: const Text('Paste Text List'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: GoogleFonts.outfit(fontSize: 18),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _showUrlDialog(context),
                icon: const Icon(Icons.public),
                label: const Text('Scan Website'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: GoogleFonts.outfit(fontSize: 18),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  _pickAndProcessImage(context);
                },
                icon: const Icon(Icons.upload_file),
                label: const Text('Upload File'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: GoogleFonts.outfit(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPasteDialog(BuildContext context) {
    final TextEditingController textController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Paste Company List'),
        content: TextField(
          controller: textController,
          maxLines: 10,
          decoration: const InputDecoration(
            hintText: 'Paste company names here (one per line)...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final text = textController.text;
              if (text.isNotEmpty) {
                Navigator.pop(context);
                _processTextAndNavigate(context, text);
              }
            },
            child: const Text('Start Prospecting'),
          ),
        ],
      ),
    );
  }

  void _showUrlDialog(BuildContext context) {
    final TextEditingController urlController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Scan Website'),
        content: TextField(
          controller: urlController,
          decoration: const InputDecoration(
            hintText: 'https://example-conference.com/sponsors',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.url,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final url = urlController.text;
              if (url.isNotEmpty) {
                Navigator.pop(ctx);
                _processUrlAndNavigate(context, url);
              }
            },
            child: const Text('Scan'),
          ),
        ],
      ),
    );
  }

  void _processTextAndNavigate(BuildContext context, String text) {
    final companies = _extractionService.extractFromText(text);
    _navigateToSwipe(context, companies);
  }

  Future<void> _processUrlAndNavigate(BuildContext context, String url) async {
    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final companies = await _extractionService.extractFromUrl(url);
      
      if (context.mounted) {
        Navigator.pop(context); // Dismiss loading
        
        if (companies.isEmpty) {
           ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No companies found on that page.')),
          );
          return;
        }

        _navigateToSwipe(context, companies);
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Dismiss loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _navigateToSwipe(BuildContext context, List<Company> companies) {
     if (companies.isEmpty) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SwipeScreen(companies: companies),
      ),
    );
  }


  Future<void> _pickAndProcessImage(BuildContext context) async {
    // Check for supported platforms (Mobile only for ML Kit)
    if (!Platform.isAndroid && !Platform.isIOS) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image parsing is only supported on Android and iOS.')),
      );
      return;
    }

    try {
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
      );

      if (result == null || result.files.single.path == null) {
        return;
      }

      if (!context.mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final String filePath = result.files.single.path!;
      final InputImage inputImage = InputImage.fromFilePath(filePath);
      final TextRecognizer textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
      await textRecognizer.close();

      if (!context.mounted) return;
      Navigator.pop(context);

      if (recognizedText.text.trim().isEmpty) {
         ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No text found in the image.')),
        );
        return;
      }

      _processTextAndNavigate(context, recognizedText.text);
    } catch (e) {
      if (context.mounted) {
        // Just keeping simple error handling from before
      }
      debugPrint('Error picking/processing image: $e');
    }
  }
}
