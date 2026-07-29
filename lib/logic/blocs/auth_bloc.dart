import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/user_model.dart';
import '../../data/services/bdapps_service.dart';
import '../../data/services/session_service.dart';

// Events
abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

/// Fired on app startup to restore the previous active session (if any).
class RestoreSession extends AuthEvent {
  const RestoreSession();
}

/// Check subscription status for [phone]. If active, log straight in.
/// If not active, emit [SubscriptionRequired] so the UI can show the
/// subscription CTA (and ultimately SendOTP).
class CheckSubscription extends AuthEvent {
  final String phone;
  const CheckSubscription(this.phone);
  @override
  List<Object?> get props => [phone];
}

/// Send OTP to [phone]. On success, emits OTPSent with the BDApps referenceNo.
class SendOTP extends AuthEvent {
  final String phone;
  const SendOTP(this.phone);
  @override
  List<Object?> get props => [phone];
}

/// Verify [otp] against BDApps [referenceNo]. On success, re-checks
/// subscription status; if active, emits Authenticated + saves session.
class VerifyOTP extends AuthEvent {
  final String phone;
  final String otp;
  final String referenceNo;
  const VerifyOTP({
    required this.phone,
    required this.otp,
    required this.referenceNo,
  });
  @override
  List<Object?> get props => [phone, otp, referenceNo];
}

class Logout extends AuthEvent {}

/// Unsubscribes the currently signed-in user from BDApps. On success the
/// local session is cleared and an [Unauthenticated] state is emitted so the
/// user can be routed back through the Subscribe flow.
class Unsubscribe extends AuthEvent {
  final String phone;
  const Unsubscribe(this.phone);
  @override
  List<Object?> get props => [phone];
}

// States
abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class Authenticated extends AuthState {
  final UserModel user;
  final String subscriptionStatus;
  const Authenticated(this.user, {required this.subscriptionStatus});
  @override
  List<Object?> get props => [user, subscriptionStatus];
}

class OTPSent extends AuthState {
  final String phone;
  final String referenceNo;
  const OTPSent({required this.phone, required this.referenceNo});
  @override
  List<Object?> get props => [phone, referenceNo];
}

class SubscriptionRequired extends AuthState {
  final String phone;
  final String? statusDetail;
  const SubscriptionRequired(this.phone, {this.statusDetail});
  @override
  List<Object?> get props => [phone, statusDetail];
}

class Unauthenticated extends AuthState {
  const Unauthenticated();
}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
  @override
  List<Object?> get props => [message];
}

// BLoC
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final BdAppsService _bdapps;
  final SessionService _session;

  AuthBloc({BdAppsService? bdapps, SessionService? session})
      : _bdapps = bdapps ?? BdAppsService(),
        _session = session ?? SessionService(),
        super(AuthInitial()) {
    on<RestoreSession>(_onRestoreSession);
    on<CheckSubscription>(_onCheckSubscription);
    on<SendOTP>(_onSendOTP);
    on<VerifyOTP>(_onVerifyOTP);
    on<Logout>(_onLogout);
    on<Unsubscribe>(_onUnsubscribe);
  }

  Future<void> _onRestoreSession(
    RestoreSession event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final session = await _session.loadSession();
      if (session == null) {
        emit(Unauthenticated());
        return;
      }
      // The user is still saved as active; we trust the saved status
      // until the next manual check. This matches the spec: "App বা
      // Website পুনরায় খুললেও যদি User Active থাকে তাহলে সরাসরি
      // Dashboard খুলবে।"
      if (!session.isActive) {
        await _session.clearSession();
        emit(Unauthenticated());
        return;
      }
      final user = UserModel(
        id: 'bdapps_${session.phone}',
        phone: session.phone,
        subscriptionStatus: SubscriptionStatus.active,
      );
      emit(Authenticated(
        user,
        subscriptionStatus: session.subscriptionStatus,
      ));
    } catch (_) {
      emit(Unauthenticated());
    }
  }

  Future<void> _onCheckSubscription(
    CheckSubscription event,
    Emitter<AuthState> emit,
  ) async {
    final phone = BdAppsService.normalizePhone(event.phone);
    emit(AuthLoading());
    try {
      // 1. Check if the user is already subscribed
      final check = await _bdapps.checkSubscription(phone);

      if (check.isActive) {
        // User is already REGISTERED or INITIAL CHARGING PENDING.
        // Save session and go straight to Dashboard.
        await _session.saveSession(
          phone: phone,
          subscriptionStatus: check.subscriptionStatus,
          subscriberId: check.subscriberId,
        );
        final user = UserModel(
          id: 'bdapps_$phone',
          phone: phone,
          subscriptionStatus: SubscriptionStatus.active,
        );
        emit(Authenticated(user, subscriptionStatus: check.subscriptionStatus));
      } else {
        // User is NOT active (New user or Unregistered).
        // Proceed to Send OTP flow.
        add(SendOTP(phone));
      }
    } catch (e) {
      emit(AuthError('Unable to check subscription. Please try again.'));
    }
  }

  Future<void> _onSendOTP(SendOTP event, Emitter<AuthState> emit) async {
    final phone = BdAppsService.normalizePhone(event.phone);
    emit(AuthLoading());
    try {
      final result = await _bdapps.sendOtp(phone);
      if (!result.success || result.referenceNo == null) {
        emit(AuthError(
          result.message ??
              result.statusDetail ??
              'Failed to send OTP. Please try again.',
        ));
        return;
      }
      emit(OTPSent(phone: phone, referenceNo: result.referenceNo!));
    } on BdAppsException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('Unable to send OTP. Please try again.'));
    }
  }

  Future<void> _onVerifyOTP(
    VerifyOTP event,
    Emitter<AuthState> emit,
  ) async {
    final phone = BdAppsService.normalizePhone(event.phone);
    emit(AuthLoading());
    try {
      // 1. Verify OTP with BDApps
      final verified = await _bdapps.verifyOtp(
        phone: phone,
        referenceNo: event.referenceNo,
        otp: event.otp,
      );

      // 2. Re-check subscription status. The spec requires this exact
      //    step: after verify_otp.php, immediately call
      //    check_subscription.php. If REGISTERED / INITIAL CHARGING
      //    PENDING → save session → Dashboard.
      final check = await _bdapps.checkSubscription(phone);

      if (check.isActive || verified.isActive) {
        await _session.saveSession(
          phone: phone,
          subscriptionStatus: check.subscriptionStatus.isNotEmpty
              ? check.subscriptionStatus
              : verified.subscriptionStatus,
          subscriberId: check.subscriberId ?? verified.subscriberId,
        );
        final user = UserModel(
          id: 'bdapps_$phone',
          phone: phone,
          subscriptionStatus: SubscriptionStatus.active,
        );
        final statusLabel = check.subscriptionStatus.isNotEmpty
            ? check.subscriptionStatus
            : verified.subscriptionStatus;
        emit(Authenticated(user, subscriptionStatus: statusLabel));
      } else {
        emit(SubscriptionRequired(
          phone,
          statusDetail: check.statusDetail ?? verified.statusDetail,
        ));
      }
    } on BdAppsException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('Unable to verify OTP. Please try again.'));
    }
  }

  Future<void> _onLogout(Logout event, Emitter<AuthState> emit) async {
    await _session.clearSession();
    emit(Unauthenticated());
  }

  Future<void> _onUnsubscribe(
    Unsubscribe event,
    Emitter<AuthState> emit,
  ) async {
    final phone = BdAppsService.normalizePhone(event.phone);
    emit(AuthLoading());
    try {
      final result = await _bdapps.unsubscribe(phone);
      if (!result.success) {
        emit(AuthError(
          result.message ??
              result.statusDetail ??
              'Unable to unsubscribe. Please try again.',
        ));
        return;
      }
      // Clear local session so the user is forced through Subscribe again.
      await _session.clearSession();
      emit(Unauthenticated());
    } on BdAppsException catch (e) {
      emit(AuthError(e.message));
    } catch (_) {
      emit(AuthError('Unable to unsubscribe. Please try again.'));
    }
  }
}
