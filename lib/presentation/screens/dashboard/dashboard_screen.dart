import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../crm/crm_screen.dart';
import '../invoice/invoice_screen.dart';
import '../inventory/inventory_screen.dart';
import '../whatsapp/whatsapp_screen.dart';
import '../facebook/facebook_order_screen.dart';
import '../courier/courier_screen.dart';
import '../ai/ai_sales_report_screen.dart';
import '../ai/ai_chat_assistant_screen.dart';
import '../expense/expense_screen.dart';
import '../ai/ai_voice_assistant_screen.dart';
import '../auth/login/subscription_verify.dart';
import '../team/team_screen.dart';
import '../orders/order_list_screen.dart';
import '../../../logic/blocs/auth_bloc.dart';
import '../../../data/services/bdapps_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isDialogOpen = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Sell Master BD'),
        actions: [
          IconButton(icon: const Icon(Icons.notifications_none), onPressed: () {}),
          IconButton(
            icon: const Icon(Icons.mic),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AiVoiceAssistantScreen()),
            ),
          ),
        ],
      ),
      // BlocConsumer listens for AuthError snackbars coming from the
      // subscribe/unsubscribe flow without rebuilding the rest of the
      // dashboard on every state change.
      body: BlocConsumer<AuthBloc, AuthState>(
        listenWhen: (prev, curr) =>
            curr is AuthError &&
            prev is! AuthError &&
            _isDialogOpen == false,
        listener: (context, state) {
          if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatsRibbon(),
                const SizedBox(height: 24),
                _buildAiBusinessScore(),
                const SizedBox(height: 24),
                _buildSubscriptionCard(context, state),
                const SizedBox(height: 24),
                const Text(
                  'Business Hub',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                _buildFeatureGrid(context),
                const SizedBox(height: 24),
                _buildAiSuggestions(),
              ],
            ),
          );
        },
      ),
    );
  }

  /// One-click Subscribe / Unsubscribe card. Reads the current phone and
  /// subscription status from the AuthBloc. Active users see a green badge
  /// + "Unsubscribe" button (with confirmation), inactive users see a red
  /// badge + "Subscribe Now" button that pushes the existing subscribe flow.
  Widget _buildSubscriptionCard(BuildContext context, AuthState state) {
    final bool isActive = state is Authenticated &&
        BdAppsService.isActiveStatus(state.subscriptionStatus);
    final String? phone = state is Authenticated ? state.user.phone : null;
    final bool loading = state is AuthLoading;

    final Color badgeColor = isActive ? AppTheme.accentColor : AppTheme.errorColor;
    final Color badgeBg = badgeColor.withValues(alpha: 0.12);
    final String badgeText = isActive ? 'ACTIVE ✓' : 'INACTIVE';
    final IconData badgeIcon = isActive ? Icons.verified : Icons.error_outline;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: badgeColor.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: badgeBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.stars, color: badgeColor, size: 22),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Subscription Status',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(badgeIcon, size: 14, color: badgeColor),
                    const SizedBox(width: 4),
                    Text(
                      badgeText,
                      style: TextStyle(
                        color: badgeColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 50,
            child: isActive
                ? ElevatedButton.icon(
                    onPressed: loading || phone == null
                        ? null
                        : () => _confirmUnsubscribe(context, phone),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.errorColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    icon: loading
                        ? const SizedBox.shrink()
                        : const Icon(Icons.unsubscribe, size: 20),
                    label: loading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.4,
                            ),
                          )
                        : const Text('Unsubscribe'),
                  )
                : ElevatedButton.icon(
                    onPressed: loading
                        ? null
                        : () => SubscriptionGate.show(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    icon: loading
                        ? const SizedBox.shrink()
                        : const Icon(Icons.subscriptions, size: 20),
                    label: loading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.4,
                            ),
                          )
                        : const Text('Subscribe Now'),
                  ),
          ),
        ],
      ),
    );
  }

  /// Asks the user to confirm before firing the unsubscribe request so a
  /// stray tap on the dashboard doesn't drop their subscription.
  Future<void> _confirmUnsubscribe(BuildContext context, String phone) async {
    if (_isDialogOpen) return;
    _isDialogOpen = true;
    // Capture bloc reference BEFORE the async gap so we don't reuse a stale
    // BuildContext after the dialog dismisses.
    final authBloc = context.read<AuthBloc>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Confirm Unsubscribe'),
          content: const Text(
            'আপনি কি নিশ্চিত যে subscription বাতিল করতে চান?\n'
            'এই action এর পর আপনাকে আবার subscribe করতে হবে।',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Yes, Unsubscribe'),
            ),
          ],
        );
      },
    );
    _isDialogOpen = false;
    if (confirmed == true) {
      authBloc.add(Unsubscribe(phone));
    }
  }

  Widget _buildStatsRibbon() {
    return SizedBox(
      height: 100,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildStatCard('Today\'s Sales', '৳12,450', Colors.green),
          _buildStatCard('Orders', '12', Colors.blue),
          _buildStatCard('Pending', '5', Colors.orange),
          _buildStatCard('COD Pending', '৳8,300', Colors.red),
          _buildStatCard('Profit', '৳4,200', Colors.teal),
          _buildStatCard('Stock Alerts', '3', Colors.amber),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildAiBusinessScore() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.indigo.shade700, Colors.indigo.shade500]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('AI Business Score', style: TextStyle(color: Colors.white70, fontSize: 14)),
                SizedBox(height: 4),
                Text('85 / 100', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('Your business is performing 15% better than last month!',
                  style: TextStyle(color: Colors.white, fontSize: 12)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
            child: const Icon(Icons.auto_awesome, color: Colors.white, size: 32),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureGrid(BuildContext context) {
    final List<Map<String, dynamic>> features = [
      {'name': 'CRM', 'icon': Icons.people, 'color': Colors.blue, 'screen': const CrmScreen()},
      {'name': 'Orders', 'icon': Icons.shopping_bag, 'color': Colors.indigo, 'screen': const OrderListScreen()},
      {'name': 'Invoice', 'icon': Icons.receipt_long, 'color': Colors.green, 'screen': const InvoiceScreen()},
      {'name': 'Inventory', 'icon': Icons.inventory, 'color': Colors.orange, 'screen': const InventoryScreen()},
      {'name': 'Expenses', 'icon': Icons.money_off, 'color': Colors.red, 'screen': const ExpenseScreen()},
      {'name': 'WhatsApp', 'icon': Icons.message, 'color': Colors.teal, 'screen': const WhatsappScreen()},
      {'name': 'FB Order', 'icon': Icons.facebook, 'color': Colors.blue.shade800, 'screen': const FacebookOrderScreen()},
      {'name': 'Courier', 'icon': Icons.local_shipping, 'color': Colors.deepOrange, 'screen': const CourierScreen()},
      {'name': 'AI Report', 'icon': Icons.analytics, 'color': Colors.purple, 'screen': const AiSalesReportScreen()},
      {'name': 'AI Chat', 'icon': Icons.smart_toy, 'color': Colors.pink, 'screen': const AiChatAssistantScreen()},
      {'name': 'AI Voice', 'icon': Icons.mic, 'color': Colors.cyan, 'screen': const AiVoiceAssistantScreen()},
      {'name': 'Team', 'icon': Icons.group, 'color': Colors.brown, 'screen': const TeamScreen()},
      {'name': 'Subscription', 'icon': Icons.stars, 'color': Colors.amber, 'screen': const SubscriptionVerifyScreen()},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemCount: features.length,
      itemBuilder: (context, index) {
        final f = features[index];
        return InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => f['screen'])),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: f['color'].withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(f['icon'], color: f['color'], size: 24),
              ),
              const SizedBox(height: 6),
              Text(f['name'], textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAiSuggestions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('AI Suggestions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.lightbulb, color: Colors.amber),
            title: const Text('Restock "Premium Hoodie"', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            subtitle: const Text('It\'s selling fast and might run out in 2 days.', style: TextStyle(fontSize: 12)),
            trailing: TextButton(onPressed: () {}, child: const Text('Order')),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.campaign, color: Colors.blue),
            title: const Text('New Campaign Suggestion', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            subtitle: const Text('Engagement is high on Facebook. Post a discount coupon!', style: TextStyle(fontSize: 12)),
            trailing: TextButton(onPressed: () {}, child: const Text('Create')),
          ),
        ),
      ],
    );
  }
}