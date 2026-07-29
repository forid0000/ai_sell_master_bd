import 'package:flutter/material.dart';

class ExpenseScreen extends StatelessWidget {
  const ExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Expense Manager')),
      body: Column(
        children: [
          _buildExpenseOverview(),
          _buildAiAnalysisCard(),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('Recent Expenses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          Expanded(child: _buildExpenseList()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildExpenseOverview() {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.red.withValues(alpha: 0.05),
      child: Column(
        children: [
          const Text('Total Expenses (This Month)', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 8),
          const Text('৳45,200', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.red)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildMiniStat('Marketing', '৳12,000'),
              _buildMiniStat('Rent', '৳20,000'),
              _buildMiniStat('Salary', '৳8,000'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }

  Widget _buildAiAnalysisCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.indigo.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.indigo.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, color: Colors.indigo, size: 20),
              SizedBox(width: 8),
              Text('AI Expense Analysis', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo)),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Highest Expense: Office Rent (44% of total).',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Text(
            'Suggestion: Your marketing cost is 15% higher than last month but conversion rate remains same. Consider optimizing your Facebook Ads.',
            style: TextStyle(fontSize: 12, color: Colors.indigo.shade900),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseList() {
    final categories = ['Rent', 'Salary', 'Transport', 'Marketing', 'Internet'];
    return ListView.builder(
      itemCount: 5,
      itemBuilder: (context, index) {
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.red.withValues(alpha: 0.1),
            child: Icon(Icons.money_off, color: Colors.red, size: 20),
          ),
          title: Text(categories[index]),
          subtitle: Text('July ${24 - index}, 2026'),
          trailing: Text('৳${(index + 1) * 1500}', style: const TextStyle(fontWeight: FontWeight.bold)),
        );
      },
    );
  }
}
