import 'package:flutter/material.dart';
import '../../../logic/services/ai_service.dart';

class AiProductDescriptionScreen extends StatefulWidget {
  const AiProductDescriptionScreen({super.key});

  @override
  State<AiProductDescriptionScreen> createState() => _AiProductDescriptionScreenState();
}

class _AiProductDescriptionScreenState extends State<AiProductDescriptionScreen> {
  final _aiService = AiService();
  final _nameController = TextEditingController();
  final _featuresController = TextEditingController();
  String _description = "";
  bool _isLoading = false;

  void _generate() async {
    setState(() => _isLoading = true);
    final features = _featuresController.text.split(',').map((e) => e.trim()).toList();
    final result = await _aiService.generateProductDescription(_nameController.text, features);
    setState(() {
      _description = result;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Product Description')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Product Name')),
            TextField(controller: _featuresController, decoration: const InputDecoration(labelText: 'Features (comma separated)')),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _isLoading ? null : _generate, child: const Text('Generate Description')),
            const SizedBox(height: 20),
            if (_isLoading) const CircularProgressIndicator(),
            if (_description.isNotEmpty)
              Expanded(
                child: SingleChildScrollView(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: SelectableText(_description),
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
