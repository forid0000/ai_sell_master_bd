import 'package:flutter/material.dart';

class CourierScreen extends StatelessWidget {
  const CourierScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Courier Hub')),
      body: Column(
        children: [
          _buildTrackingHeader(),
          Expanded(child: _buildCourierList()),
        ],
      ),
    );
  }

  Widget _buildTrackingHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.deepOrange.withValues(alpha: 0.05),
      child: Column(
        children: [
          TextField(
            decoration: InputDecoration(
              hintText: 'Enter Tracking ID',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(icon: const Icon(Icons.qr_code_scanner), onPressed: () {}),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildDeliveryStat('In Transit', '45', Colors.blue),
              _buildDeliveryStat('Delivered', '1,204', Colors.green),
              _buildDeliveryStat('Returns', '12', Colors.red),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildCourierList() {
    final couriers = [
      {'name': 'SteadFast', 'logo': Icons.flash_on, 'color': Colors.red},
      {'name': 'Pathao Courier', 'logo': Icons.motorcycle, 'color': Colors.deepOrange},
      {'name': 'RedX Delivery', 'logo': Icons.local_shipping, 'color': Colors.redAccent},
      {'name': 'Paperfly', 'logo': Icons.airplanemode_active, 'color': Colors.blue},
      {'name': 'Sundarban', 'logo': Icons.forest, 'color': Colors.green},
      {'name': 'eCourier', 'logo': Icons.electric_bike, 'color': Colors.indigo},
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: couriers.length,
      itemBuilder: (context, index) {
        final c = couriers[index];
        return Card(
          child: ListTile(
            leading: CircleAvatar(backgroundColor: (c['color'] as Color).withValues(alpha: 0.1), child: Icon(c['logo'] as IconData, color: c['color'] as Color)),
            title: Text(c['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Auto-booking Available'),
            trailing: ElevatedButton(onPressed: () {}, child: const Text('Connect')),
          ),
        );
      },
    );
  }
}
