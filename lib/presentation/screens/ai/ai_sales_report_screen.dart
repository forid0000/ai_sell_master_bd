import 'package:flutter/material.dart';
import '../../../logic/services/ai_service.dart';

class AiSalesReportScreen extends StatefulWidget {
  const AiSalesReportScreen({super.key});

  @override
  State<AiSalesReportScreen> createState() => _AiSalesReportScreenState();
}

class _AiSalesReportScreenState extends State<AiSalesReportScreen> {
  final _aiService = AiService();
  String _analysis = "";
  bool _isLoading = false;

  void _analyzeData() async {
    setState(() => _isLoading = true);
    // Mock data for analysis
    const mockData = "Last 30 days: Total Sales ৳150,000, 45 orders, Top product: Blue T-shirt. Returns: 5%.";
    final result = await _aiService.analyzeSalesReport(mockData);
    setState(() {
      _analysis = result;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Sales Analysis')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Business Performance Analysis', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            if (_analysis.isEmpty && !_isLoading)
              ElevatedButton.icon(
                onPressed: _analyzeData,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Generate AI Insights'),
              ),
            if (_isLoading)
              const Center(child: CircularProgressIndicator()),
            if (_analysis.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(_analysis),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
