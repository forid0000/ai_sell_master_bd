import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../data/services/bdapps_service.dart';
import '../../../../logic/blocs/auth_bloc.dart';
import 'otp_verify.dart';

/// Fallback screen reached when the user is not subscribed yet. The actual
/// BDApps 2.78 BDT flow is initiated from here by re-using the same login
/// pipeline (check → send OTP if needed).
class SubscriptionVerifyScreen extends StatefulWidget {
  final String? prefillPhone;
  const SubscriptionVerifyScreen({super.key, this.prefillPhone});

  @override
  State<SubscriptionVerifyScreen> createState() => _SubscriptionVerifyScreenState();
}

class _SubscriptionVerifyScreenState extends State<SubscriptionVerifyScreen> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    if (widget.prefillPhone != null) {
      _phoneController.text = widget.prefillPhone!;
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;
    final raw = _phoneController.text.trim();
    final normalized = BdAppsService.normalizePhone(raw);
    if (!RegExp(r'^01[3-9][0-9]{8}$').hasMatch(normalized)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid 11-digit Bangladeshi number.')),
      );
      return;
    }
    context.read<AuthBloc>().add(CheckSubscription(normalized));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Subscription')),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is OTPSent) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OTPVerifyScreen(
                  phone: state.phone,
                  referenceNo: state.referenceNo,
                ),
              ),
            );
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          } else if (state is SubscriptionRequired) {
            context.read<AuthBloc>().add(SendOTP(state.phone));
          }
        },
        builder: (context, state) {
          final loading = state is AuthLoading;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.blue.shade600, Colors.indigo.shade600],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Robi & Airtel Only',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Subscription Charge: 2.78 BDT including VAT + SD + SC',
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Enter your phone number to continue.',
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    enabled: !loading,
                    decoration: const InputDecoration(
                      hintText: '01XXXXXXXXX',
                      prefixIcon: Icon(Icons.phone_android),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your phone number';
                      }
                      final n = BdAppsService.normalizePhone(value.trim());
                      if (!RegExp(r'^01[3-9][0-9]{8}$').hasMatch(n)) {
                        return 'Enter a valid 11-digit Bangladeshi number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: loading ? null : _continue,
                      child: loading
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
            ),
          );
        },
      ),
    );
  }
}

/// Convenience push dialog from the LoginScreen.
class SubscriptionGate {
  static Future<void> show(BuildContext context, {String? phone}) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SubscriptionVerifyScreen(prefillPhone: phone),
      ),
    );
  }
}
