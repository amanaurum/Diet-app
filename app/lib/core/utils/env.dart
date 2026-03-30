import 'package:flutter_dotenv/flutter_dotenv.dart';

/// App-level environment configuration read from .env
class Env {
  Env._();

  /// Base URL for the Thali backend API.
  /// Falls back to localhost if BACKEND_URL is not set in .env.
  static String get backendUrl =>
      dotenv.env['BACKEND_URL'] ?? 'http://localhost:8000';
}
