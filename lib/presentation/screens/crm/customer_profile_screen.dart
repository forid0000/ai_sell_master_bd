import 'package:flutter/material.dart';
import '../../../data/models/customer_model.dart';

class CustomerProfileScreen extends StatelessWidget {
  final CustomerModel customer;

  const CustomerProfileScreen({super.key, required this.customer});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(customer.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildAiInsights(),
            const SizedBox(height: 24),
            _buildStats(),
            const SizedBox(height: 24),
            _buildActionButtons(),
            const SizedBox(height: 24),
            _buildPurchaseHistory(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        const CircleAvatar(radius: 50, child: Icon(Icons.person, size: 50)),
        const SizedBox(height: 12),
        Text(customer.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        Text(customer.phone, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: customer.tags.map((tag) => Chip(label: Text(tag, style: const TextStyle(fontSize: 10)))).toList(),
        ),
      ],
    );
  }

  Widget _buildAiInsights() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.purple.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.purple.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: Colors.purple),
              const SizedBox(width: 8),
              const Text('AI Insights', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.purple)),
              const Spacer(),
              if (customer.isHighValue)
                const Chip(label: Text('VIP', style: TextStyle(color: Colors.white)), backgroundColor: Colors.amber),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInsightItem('Churn Risk', '${(customer.churnRisk * 100).toInt()}%', 
                customer.churnRisk > 0.5 ? Colors.red : Colors.green),
              _buildInsightItem('Best Contact', '6:00 PM', Colors.blue),
              _buildInsightItem('LTV', '৳${customer.lifetimeValue}', Colors.teal),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInsightItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildStats() {
    return Row(
      children: [
        Expanded(child: _buildStatBox('Due', '৳${customer.dueAmount}', Colors.red)),
        const SizedBox(width: 12),
        Expanded(child: _buildStatBox('Rating', '${customer.rating}', Colors.amber)),
      ],
    );
  }

  Widget _buildStatBox(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildCircleAction(Icons.phone, 'Call', Colors.green),
        _buildCircleAction(Icons.message, 'WhatsApp', Colors.teal),
        _buildCircleAction(Icons.history, 'Timeline', Colors.blue),
        _buildCircleAction(Icons.edit, 'Notes', Colors.orange),
      ],
    );
  }

  Widget _buildCircleAction(IconData icon, String label, Color color) {
    return Column(
      children: [
        CircleAvatar(backgroundColor: color.withValues(alpha: 0.1), child: Icon(icon, color: color)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildPurchaseHistory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Purchase History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 3,
          itemBuilder: (context, index) {
            return Card(
              child: ListTile(
                title: const Text('Order #12345'),
                subtitle: const Text('3 items • ৳1,250'),
                trailing: const Text('Delivered', style: TextStyle(color: Colors.green)),
              ),
            );
          },
        ),
      ],
    );
  }
}
