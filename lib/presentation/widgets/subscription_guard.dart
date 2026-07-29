import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/blocs/auth_bloc.dart';
import '../../data/models/user_model.dart';
import '../screens/auth/login/subscription_verify.dart';

class SubscriptionGuard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onAction;
  final bool isFullPage;

  const SubscriptionGuard({
    super.key,
    required this.child,
    this.onAction,
    this.isFullPage = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        bool isSubscribed = false;
        if (state is Authenticated) {
          isSubscribed = state.user.subscriptionStatus == SubscriptionStatus.active;
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: isSubscribed && onAction != null
              ? onAction
              : () => _showSubscriptionPrompt(context),
          child: AbsorbPointer(
            absorbing: !isSubscribed,
            child: child,
          ),
        );
      },
    );
  }

  void _showSubscriptionPrompt(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, size: 48, color: Colors.orange),
            const SizedBox(height: 16),
            const Text(
              'Subscription Required',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Please subscribe to unlock this feature and manage your business efficiently.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SubscriptionVerifyScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('View Plans'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Maybe Later'),
            ),
          ],
        ),
      ),
    );
  }
}
