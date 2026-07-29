import 'package:postgres/postgres.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';

class UserRepository {
  final DatabaseService _db = DatabaseService();

  Future<UserModel?> getUser(String id) async {
    final result = await _db.execute(
      'SELECT * FROM users WHERE id = @id',
      parameters: {'id': id},
    );

    if (result.isEmpty) return null;
    return _mapRowToUser(result.first);
  }

  Future<void> syncUser(UserModel user) async {
    final existing = await getUser(user.id);
    if (existing == null) {
      await _db.execute(
        'INSERT INTO users (id, phone, email, display_name, subscription_status) '
        'VALUES (@id, @phone, @email, @displayName, @subscriptionStatus)',
        parameters: {
          'id': user.id,
          'phone': user.phone,
          'email': user.email,
          'displayName': user.displayName,
          'subscriptionStatus': user.subscriptionStatus.name,
        },
      );
    } else {
      await _db.execute(
        'UPDATE users SET phone = @phone, email = @email, display_name = @displayName, '
        'subscription_status = @subscriptionStatus WHERE id = @id',
        parameters: {
          'id': user.id,
          'phone': user.phone,
          'email': user.email,
          'displayName': user.displayName,
          'subscriptionStatus': user.subscriptionStatus.name,
        },
      );
    }
  }

  UserModel _mapRowToUser(ResultRow row) {
    final map = row.toColumnMap();
    return UserModel(
      id: map['id'] as String,
      phone: map['phone'] as String,
      email: map['email'] as String?,
      displayName: map['display_name'] as String?,
      subscriptionStatus: SubscriptionStatus.values.firstWhere(
        (e) => e.name == map['subscription_status'],
        orElse: () => SubscriptionStatus.inactive,
      ),
      isFacebookConnected: map['is_facebook_connected'] as bool? ?? false,
      fbPageAccessToken: map['fb_page_access_token'] as String?,
      fbPageId: map['fb_page_id'] as String?,
      isWhatsAppConnected: map['is_whatsapp_connected'] as bool? ?? false,
      connectedWhatsAppNumber: map['connected_whatsapp_number'] as String?,
    );
  }
}
