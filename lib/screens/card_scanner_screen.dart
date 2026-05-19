import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/card_details.dart';
import '../parsers/card_parser.dart';
import '../widgets/scan_preview_widget.dart';
import '../widgets/result_card_widget.dart';
import '../widgets/error_state_widget.dart';

class CardScannerScreen extends StatefulWidget {
  const CardScannerScreen({Key? key}) : super(key: key);

  @override
  State<CardScannerScreen> createState() => _CardScannerScreenState();
}

class _CardScannerScreenState extends State<CardScannerScreen> {
  final ImagePicker _picker = ImagePicker();
  final TextRecognizer _textRecognizer = TextRecognizer();
  
  String? _imagePath;
  CardDetails? _cardDetails;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _textRecognizer.close();
    super.dispose();
  }

  Future<void> _processImage(ImageSource source) async {
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        setState(() {
          _errorMessage = 'Camera permission is required to scan cards.';
        });
        return;
      }
    }

    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image == null) return;

      setState(() {
        _imagePath = image.path;
        _isLoading = true;
        _errorMessage = null;
        _cardDetails = null;
      });

      final inputImage = InputImage.fromFilePath(image.path);
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
      
      final parsedDetails = CardParser.parseCard(recognizedText.text);

      setState(() {
        if (parsedDetails.cardNumber != null || parsedDetails.cardHolderName != null) {
          _cardDetails = parsedDetails;
        } else {
          _errorMessage = 'Could not detect any card details. Please ensure the image is clear and try again.';
        }
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error processing image: \$e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Card')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _processImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Open Camera'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _processImage(ImageSource.gallery),
                    icon: const Icon(Icons.image),
                    label: const Text('Upload Image'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_errorMessage != null)
              ErrorStateWidget(
                message: _errorMessage!,
                onRetry: () => setState(() => _errorMessage = null),
              )
            else if (_imagePath != null && _cardDetails != null)
              _buildResultSection()
            else
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Text(
                    'Capture or select an image to scan your card',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ScanPreviewWidget(imagePath: _imagePath!),
        const SizedBox(height: 32),
        ResultCardWidget(
          title: 'Card Details',
          trailingIcon: const Icon(Icons.credit_score, color: Colors.green),
          fields: {
            'Card Number': _cardDetails!.maskedNumber,
            'Expiry Date': _cardDetails!.expiryDate,
            'Card Holder': _cardDetails!.cardHolderName,
            'Valid': _cardDetails!.isValid ? '✅ Yes' : '❌ No',
          },
        ),
      ],
    );
  }
}
