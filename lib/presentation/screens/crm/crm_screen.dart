import 'package:flutter/material.dart';
import '../../../data/models/customer_model.dart';
import 'customer_profile_screen.dart';

class CrmScreen extends StatelessWidget {
  const CrmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Mock data for display
    final customers = List.generate(10, (index) => CustomerModel(
      id: '$index',
      name: 'Customer Name ${index + 1}',
      phone: '0170000000$index',
      tags: ['Regular', index % 2 == 0 ? 'VIP' : 'New'],
      lifetimeValue: (index + 1) * 2500,
      dueAmount: index % 3 == 0 ? 500 : 0,
      rating: 4.5,
      isHighValue: index % 2 == 0,
      churnRisk: index * 0.1,
    ));

    return Scaffold(
      appBar: AppBar(
        title: const Text('CRM - Customer Management'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(icon: const Icon(Icons.filter_list), onPressed: () {}),
        ],
      ),
      body: ListView.builder(
        itemCount: customers.length,
        itemBuilder: (context, index) {
          final customer = customers[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: customer.isHighValue ? Colors.amber.withValues(alpha: 0.1) : Colors.blue.withValues(alpha: 0.1),
              child: Icon(Icons.person, color: customer.isHighValue ? Colors.amber : Colors.blue),
            ),
            title: Text(customer.name),
            subtitle: Text('${customer.phone} • LTV: ৳${customer.lifetimeValue}'),
            trailing: customer.dueAmount > 0 
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                  child: Text('৳${customer.dueAmount}', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12)),
                )
              : const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => CustomerProfileScreen(customer: customer))),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.person_add),
      ),
    );
  }
}
