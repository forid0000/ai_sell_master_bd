import 'package:flutter/material.dart';

class FacebookOrderScreen extends StatelessWidget {
  const FacebookOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Facebook Business'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Inbox', icon: Icon(Icons.mail)),
              Tab(text: 'Comments', icon: Icon(Icons.comment)),
              Tab(text: 'Orders', icon: Icon(Icons.shopping_cart)),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _FacebookInboxView(),
            _FacebookCommentsView(),
            _FacebookOrdersListView(),
          ],
        ),
      ),
    );
  }
}

class _FacebookInboxView extends StatelessWidget {
  const _FacebookInboxView();
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 5,
      itemBuilder: (context, index) {
        return ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person)),
          title: Text('User Name $index'),
          subtitle: const Text('I want to order this product...'),
          trailing: ElevatedButton(onPressed: () {}, child: const Text('Create Order')),
        );
      },
    );
  }
}

class _FacebookCommentsView extends StatelessWidget {
  const _FacebookCommentsView();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.comment, size: 64, color: Colors.blue),
          const SizedBox(height: 16),
          const Text('Scan comments for "Price?" or "Order"'),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: () {}, child: const Text('Start AI Scan')),
        ],
      ),
    );
  }
}

class _FacebookOrdersListView extends StatelessWidget {
  const _FacebookOrdersListView();
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 3,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.all(8),
          child: ListTile(
            title: const Text('Order #FB-9921'),
            subtitle: const Text('Customer: Rahim Ahmed\nTotal: ৳1,500'),
            trailing: const Chip(label: Text('Imported')),
          ),
        );
      },
    );
  }
}
