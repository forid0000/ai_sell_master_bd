import 'package:flutter/material.dart';
import '../../../data/models/customer_model.dart';

class CustomerDetailsScreen extends StatelessWidget {
  final CustomerModel customer;

  const CustomerDetailsScreen({super.key, required this.customer});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // TODO: Edit customer
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              // TODO: Delete customer
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card with avatar + name
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.1),
                      child: Text(
                        customer.name.isNotEmpty
                            ? customer.name[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            customer.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            customer.phone,
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Quick stats
            Row(
              children: [
                _StatCard(
                  label: 'Due',
                  value: '৳${customer.dueAmount.toStringAsFixed(0)}',
                ),
                const SizedBox(width: 12),
                _StatCard(
                  label: 'Lifetime',
                  value: '৳${customer.lifetimeValue.toStringAsFixed(0)}',
                ),
                const SizedBox(width: 12),
                _StatCard(
                  label: 'Rating',
                  value: customer.rating.toStringAsFixed(1),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Details section
            const Text(
              'Information',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  _InfoTile(
                    icon: Icons.location_on,
                    label: 'Address',
                    value: customer.address ?? 'N/A',
                  ),
                  const Divider(height: 1),
                  _InfoTile(
                    icon: Icons.cake_outlined,
                    label: 'Birthday',
                    value: customer.birthday != null
                        ? '${customer.birthday!.day}/${customer.birthday!.month}/${customer.birthday!.year}'
                        : 'N/A',
                  ),
                  const Divider(height: 1),
                  _InfoTile(
                    icon: Icons.note_outlined,
                    label: 'Notes',
                    value: customer.notes ?? 'N/A',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // AI Insights
            const Text(
              'AI Insights',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.star, color: Colors.amber),
                    title: const Text('High Value Customer'),
                    trailing: Text(customer.isHighValue ? 'Yes' : 'No'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.trending_down,
                      color: Colors.redAccent,
                    ),
                    title: const Text('Churn Risk'),
                    trailing: Text(
                      '${(customer.churnRisk * 100).toStringAsFixed(0)}%',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // TODO: Call customer
                    },
                    icon: const Icon(Icons.phone),
                    label: const Text('Call'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // TODO: New order for this customer
                    },
                    icon: const Icon(Icons.shopping_cart),
                    label: const Text('New Order'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;

  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(label, style: TextStyle(color: Colors.grey[600])),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value),
    );
  }
}
