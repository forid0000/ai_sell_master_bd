import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/invoice_generator.dart';
import '../../../logic/blocs/order_bloc.dart';
import '../../../logic/blocs/auth_bloc.dart';
import '../../../data/models/order_model.dart';
import '../../widgets/subscription_guard.dart';
import 'add_order_screen.dart';

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  void _loadOrders() {
    final authState = context.read<AuthBloc>().state;
    String ownerId = '';
    if (authState is Authenticated) ownerId = authState.user.id;

    if (ownerId.isNotEmpty) {
      context.read<OrderBloc>().add(LoadOrders(ownerId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Orders'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'All'),
              Tab(text: 'Pending'),
              Tab(text: 'Confirmed'),
              Tab(text: 'Courier'),
              Tab(text: 'Delivered'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildOrderTab('All'),
            _buildOrderTab('Pending'),
            _buildOrderTab('Confirmed'),
            _buildOrderTab('Courier'),
            _buildOrderTab('Delivered'),
          ],
        ),
        floatingActionButton: SubscriptionGuard(
          onAction: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddOrderScreen()),
            );
          },
          child: FloatingActionButton(
            onPressed: () {},
            child: const Icon(Icons.add_shopping_cart),
          ),
        ),
      ),
    );
  }

  Widget _buildOrderTab(String status) {
    return BlocBuilder<OrderBloc, OrderState>(
      builder: (context, state) {
        if (state is OrderLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is OrderError) {
          return Center(child: Text('Error: ${state.message}'));
        } else if (state is OrdersLoaded) {
          final filteredOrders = status == 'All' 
              ? state.orders 
              : state.orders.where((o) => o.status.name.toLowerCase() == status.toLowerCase()).toList();
          
          if (filteredOrders.isEmpty) {
            return Center(child: Text('No $status orders found.'));
          }

          return RefreshIndicator(
            onRefresh: () async => _loadOrders(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredOrders.length,
              itemBuilder: (context, index) {
                final order = filteredOrders[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ExpansionTile(
                    title: Text('Order #${order.id.substring(0, 8)}'),
                    subtitle: Text('Total: ৳${order.totalAmount} • Status: ${order.status.name}'),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            _buildDetailRow('Courier', order.courierName ?? 'N/A'),
                            _buildDetailRow('Tracking ID', order.trackingId ?? 'N/A'),
                            const Divider(),
                            ...order.items.map((item) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('${item.productName} x${item.quantity}'),
                                  Text('৳${item.price * item.quantity}'),
                                ],
                              ),
                            )),
                            const Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildActionChip(Icons.edit, 'Edit', Colors.orange, order),
                                _buildActionChip(Icons.picture_as_pdf, 'Invoice', Colors.red, order),
                                _buildActionChip(Icons.share, 'Share', Colors.green, order),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        }
        return const Center(child: Text('Start adding orders!'));
      },
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildActionChip(IconData icon, String label, Color color, OrderModel order) {
    return SubscriptionGuard(
      onAction: () {
        if (label == 'Invoice') {
          InvoiceGenerator.generateAndPrint();
        }
      },
      child: Column(
        children: [
          IconButton(
            icon: Icon(icon, color: color),
            onPressed: () {},
          ),
          Text(label, style: TextStyle(fontSize: 10, color: color)),
        ],
      ),
    );
  }
}
