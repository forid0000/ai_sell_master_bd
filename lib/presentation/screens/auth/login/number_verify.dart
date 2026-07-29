import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../data/services/bdapps_service.dart';
import '../../../../logic/blocs/auth_bloc.dart';
import 'otp_verify.dart';

class NumberVerifyScreen extends StatefulWidget {
  const NumberVerifyScreen({super.key});

  @override
  State<NumberVerifyScreen> createState() => _NumberVerifyScreenState();
}

class _NumberVerifyScreenState extends State<NumberVerifyScreen> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  String _cleanAndNormalize(String raw) {
    String digitsOnly = raw.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.startsWith('880') && digitsOnly.length == 13) {
      digitsOnly = digitsOnly.substring(2);
    } else if (digitsOnly.startsWith('0880') && digitsOnly.length == 14) {
      digitsOnly = digitsOnly.substring(3);
    }
    if (digitsOnly.length == 10 && digitsOnly.startsWith('1')) {
      digitsOnly = '0$digitsOnly';
    }
    return BdAppsService.normalizePhone(digitsOnly);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final raw = _phoneController.text.trim();
    final normalized = _cleanAndNormalize(raw);

    if (!RegExp(r'^tel:8801[3-9][0-9]{8}$').hasMatch(normalized)) {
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
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Welcome to\nAI Sell Master BD',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Manage your Facebook business easily.',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    const SizedBox(height: 48),
                    const Text(
                      'Phone Number',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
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
                        String digitsOnly = value.replaceAll(RegExp(r'\D'), '');
                        if (digitsOnly.startsWith('880') && digitsOnly.length == 13) {
                          digitsOnly = digitsOnly.substring(2);
                        } else if (digitsOnly.length == 10 && digitsOnly.startsWith('1')) {
                          digitsOnly = '0$digitsOnly';
                        }
                        if (!RegExp(r'^01[3-9][0-9]{8}$').hasMatch(digitsOnly)) {
                          return 'Enter a valid 11-digit Bangladeshi number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: loading ? null : _submit,
                        child: loading
                            ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.4,
                          ),
                        )
                            : const Text('Continue'),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const _ChargingInfo(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ChargingInfo extends StatelessWidget {
  const _ChargingInfo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.sim_card, size: 18, color: Colors.blue),
              SizedBox(width: 6),
              Text(
                'Robi & Airtel Only',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          SizedBox(height: 6),
          Text(
            'Subscription Charge: 2.78 BDT including VAT + SD + SC',
            style: TextStyle(fontSize: 13, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
