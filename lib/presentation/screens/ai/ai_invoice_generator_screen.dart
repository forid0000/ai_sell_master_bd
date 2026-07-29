import 'package:flutter/material.dart';

class AiInvoiceGeneratorScreen extends StatelessWidget {
  const AiInvoiceGeneratorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Invoice Generator')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text('Describe the items and prices, or upload a handwritten note, and AI will create an invoice for you.'),
            const SizedBox(height: 20),
            const TextField(
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'e.g. 2 shirts 500 each, 1 pant 1200, delivery 100',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(onPressed: () {}, icon: const Icon(Icons.camera_alt), label: const Text('Upload Image')),
                ElevatedButton.icon(onPressed: () {}, icon: const Icon(Icons.auto_awesome), label: const Text('Generate')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
