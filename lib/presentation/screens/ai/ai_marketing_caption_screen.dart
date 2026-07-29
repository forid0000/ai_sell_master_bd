import 'package:flutter/material.dart';
import '../../../logic/services/ai_service.dart';

class AiMarketingCaptionScreen extends StatefulWidget {
  const AiMarketingCaptionScreen({super.key});

  @override
  State<AiMarketingCaptionScreen> createState() => _AiMarketingCaptionScreenState();
}

class _AiMarketingCaptionScreenState extends State<AiMarketingCaptionScreen> {
  final _aiService = AiService();
  final _productController = TextEditingController();
  String _caption = "";
  bool _isLoading = false;

  void _generate() async {
    setState(() => _isLoading = true);
    final result = await _aiService.generateMarketingCaption(_productController.text, "Facebook");
    setState(() {
      _caption = result;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Marketing Captions')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _productController,
              decoration: const InputDecoration(labelText: 'Product Name', hintText: 'e.g. Premium Leather Wallet'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _isLoading ? null : _generate, child: const Text('Generate Caption')),
            const SizedBox(height: 20),
            if (_isLoading) const CircularProgressIndicator(),
            if (_caption.isNotEmpty)
              Expanded(
                child: SingleChildScrollView(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: SelectableText(_caption),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
