import 'package:postgres/postgres.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:developer' as developer;

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  Connection? _connection;

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  Future<Connection> get connection async {
    if (_connection != null && _connection!.isOpen) {
      return _connection!;
    }
    _connection = await _openConnection();
    return _connection!;
  }

  Future<Connection> _openConnection() async {
    final databaseUrl = dotenv.env['DATABASE_URL'];
    if (databaseUrl == null || databaseUrl.isEmpty) {
      throw Exception('DATABASE_URL not found in .env file');
    }

    try {
      final conn = await Connection.open(
        Endpoint(
          host: Uri.parse(databaseUrl).host,
          database: Uri.parse(databaseUrl).pathSegments.first,
          username: Uri.parse(databaseUrl).userInfo.split(':').first,
          password: Uri.parse(databaseUrl).userInfo.split(':').last,
          port: Uri.parse(databaseUrl).port != 0 ? Uri.parse(databaseUrl).port : 5432,
        ),
        settings: const ConnectionSettings(
          sslMode: SslMode.require,
        ),
      );
      developer.log('Database connection opened successfully');
      return conn;
    } catch (e) {
      developer.log('Error opening database connection: $e');
      rethrow;
    }
  }

  Future<Result> execute(String query, {Map<String, dynamic>? parameters}) async {
    final conn = await connection;
    try {
      if (parameters != null) {
        return await conn.execute(Sql.named(query), parameters: parameters);
      } else {
        return await conn.execute(query);
      }
    } catch (e) {
      developer.log('Error executing query: $e');
      rethrow;
    }
  }

  Future<void> close() async {
    if (_connection != null && _connection!.isOpen) {
      await _connection!.close();
      _connection = null;
      developer.log('Database connection closed');
    }
  }

  /// Simple test to verify connection
  Future<bool> testConnection() async {
    try {
      final result = await execute('SELECT 1');
      return result.isNotEmpty;
    } catch (e) {
      developer.log('Test connection failed: $e');
      return false;
    }
  }

  Future<void> initializeSchema(String sql) async {
    final conn = await connection;
    try {
      // Split the SQL into individual statements
      final statements = sql
          .split(';')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty && !s.startsWith('--'))
          .toList();

      for (final statement in statements) {
        try {
          await conn.execute(statement);
        } catch (e) {
          developer.log('Warning: Error executing schema statement: $e');
          // Continue with other statements even if one fails (e.g., extension already exists)
        }
      }
      developer.log('Database schema initialization completed');
    } catch (e) {
      developer.log('Critical error initializing database schema: $e');
      rethrow;
    }
  }
}
