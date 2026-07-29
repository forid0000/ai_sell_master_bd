import 'package:flutter/material.dart';

class WhatsappScreen extends StatelessWidget {
  const WhatsappScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WhatsApp Business Hub')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildQuickActions(),
            const SizedBox(height: 24),
            const Text('Message Templates', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildTemplateCard('Order Confirmation', 'Hello [Name], your order #[ID] is confirmed!'),
            _buildTemplateCard('Delivery Update', 'Hi [Name], your parcel is out for delivery.'),
            _buildTemplateCard('Payment Reminder', 'Dear [Name], a payment of [Amount] is due.'),
            const SizedBox(height: 24),
            _buildBulkMessageCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildAction(Icons.send, 'Send Invoice', Colors.green),
        _buildAction(Icons.update, 'Status Update', Colors.blue),
        _buildAction(Icons.reply, 'Auto Reply', Colors.orange),
      ],
    );
  }

  Widget _buildAction(IconData icon, String label, Color color) {
    return Column(
      children: [
        CircleAvatar(radius: 28, backgroundColor: color.withValues(alpha: 0.1), child: Icon(icon, color: color)),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildTemplateCard(String title, String preview) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(preview, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.edit),
      ),
    );
  }

  Widget _buildBulkMessageCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.teal.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.teal.withValues(alpha: 0.1))),
      child: Column(
        children: [
          const Row(
            children: [
              Icon(Icons.group, color: Colors.teal),
              SizedBox(width: 8),
              Text('Bulk Promotion', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal)),
            ],
          ),
          const SizedBox(height: 12),
          const Text('Send marketing messages to 450+ customers at once.', style: TextStyle(fontSize: 12)),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white), child: const Text('Start Campaign'))),
        ],
      ),
    );
  }
}
