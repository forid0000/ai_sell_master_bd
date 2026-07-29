import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../logic/blocs/auth_bloc.dart';

class OTPVerifyScreen extends StatefulWidget {
  final String phone;
  final String referenceNo;
  const OTPVerifyScreen({
    super.key,
    required this.phone,
    required this.referenceNo,
  });

  @override
  State<OTPVerifyScreen> createState() => _OTPVerifyScreenState();
}

class _OTPVerifyScreenState extends State<OTPVerifyScreen> {
  final _otpController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _otpController.addListener(_onChanged);
  }

  @override
  void dispose() {
    _otpController.removeListener(_onChanged);
    _otpController.dispose();
    super.dispose();
  }

  void _onChanged() {
    final text = _otpController.text;
    if (text.length == 6 && RegExp(r'^\d{6}$').hasMatch(text)) {
      // Auto-verify when 6 digits are entered.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final state = context.read<AuthBloc>().state;
        if (state is AuthLoading) return;
        context.read<AuthBloc>().add(VerifyOTP(
              phone: widget.phone,
              otp: text,
              referenceNo: widget.referenceNo,
            ));
      });
    }
    setState(() {}); // re-render to enable/disable the verify button
  }

  void _verify() {
    final text = _otpController.text.trim();
    if (text.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the 6-digit OTP.')),
      );
      return;
    }
    context.read<AuthBloc>().add(VerifyOTP(
          phone: widget.phone,
          otp: text,
          referenceNo: widget.referenceNo,
        ));
  }

  void _resend() {
    context.read<AuthBloc>().add(SendOTP(widget.phone));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify OTP')),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is OTPSent) {
            // ReferenceNo rotated — update ours.
            // We can't mutate widget from here, so just inform the user.
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('A new OTP has been sent.')),
            );
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
            _otpController.clear();
          } else if (state is Authenticated) {
            // Pop back to root — AuthWrapper will render Dashboard.
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        },
        builder: (context, state) {
          final loading = state is AuthLoading;
          final canVerify = _otpController.text.length == 6 && !loading;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 24),
                Text(
                  'Enter the OTP sent to\n${widget.phone.replaceAll('tel:880', '0')}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 32),
                TextField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 6,
                  enabled: !loading,
                  style: const TextStyle(fontSize: 24, letterSpacing: 8),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: const InputDecoration(
                    counterText: '',
                    hintText: '000000',
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: canVerify ? _verify : null,
                    child: loading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.4,
                            ),
                          )
                        : const Text('Verify'),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: loading ? null : _resend,
                  child: const Text('Resend OTP'),
                ),
                const SizedBox(height: 24),
                const _ChargingInfo(),
              ],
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
