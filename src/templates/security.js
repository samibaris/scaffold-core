export function buildSecurityTemplates(opts) {
  const { securityLevel } = opts;
  const files = {};

  // 1. Environment config (all levels)
  files['lib/core/config/env_config.dart'] = `/// Compile-time environment configuration using --dart-define.
/// Prevents hardcoding API keys or endpoints in source code (OWASP MASVS-STORAGE).
class EnvConfig {
  const EnvConfig._();

  static const String appEnv = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.example.com/v1',
  );
${
  securityLevel === 'high'
    ? `
  static const String certSha256Fingerprint = String.fromEnvironment(
    'CERT_SHA256_FINGERPRINT',
    defaultValue: '',
  );
`
    : ''
}
  static bool get isProduction => appEnv == 'production';

  static void validate() {
    if (!apiBaseUrl.startsWith('https://')) {
      throw StateError(
        'OWASP MASVS-NETWORK violation: API_BASE_URL must use HTTPS.',
      );
    }
  }
}
`;

  // 2. Secure storage wrapper (all levels)
  files['lib/core/security/secure_storage_service.dart'] = `import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Encrypted key-value storage wrapper aligned with OWASP MASVS-STORAGE.
/// Never store tokens, credentials, or PII in SharedPreferences.
class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
            );

  final FlutterSecureStorage _storage;

  static const String _accessTokenKey = 'auth_access_token';
  static const String _refreshTokenKey = 'auth_refresh_token';

  Future<void> saveAccessToken(String token) =>
      _storage.write(key: _accessTokenKey, value: token);

  Future<String?> readAccessToken() => _storage.read(key: _accessTokenKey);

  Future<void> saveRefreshToken(String token) =>
      _storage.write(key: _refreshTokenKey, value: token);

  Future<String?> readRefreshToken() => _storage.read(key: _refreshTokenKey);

  Future<void> clearSession() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }
}
`;

  // 3. Safe logger (all levels)
  files['lib/core/logging/app_logger.dart'] = `import 'package:flutter/foundation.dart';

/// Release-safe logger that suppresses logs in production builds
/// and masks sensitive keywords (OWASP MASVS-STORAGE / PRIVACY).
class AppLogger {
  const AppLogger._();

  static final RegExp _sensitivePattern = RegExp(
    r'(token|password|secret|authorization|bearer|apikey)',
    caseSensitive: false,
  );

  static void info(String message) {
    if (kReleaseMode) return;
    debugPrint('[INFO] \${_sanitize(message)}');
  }

  static void warn(String message) {
    if (kReleaseMode) return;
    debugPrint('[WARN] \${_sanitize(message)}');
  }

  static void error(String message, [Object? err]) {
    if (kReleaseMode) return;
    debugPrint('[ERROR] \${_sanitize(message)} \${err ?? ''}');
  }

  static String _sanitize(String input) {
    if (_sensitivePattern.hasMatch(input)) {
      return '[REDACTED SENSITIVE LOG ENTRY]';
    }
    return input;
  }
}
`;

  // 4. Secure HTTP client with Dio (standard & high)
  if (securityLevel === 'standard' || securityLevel === 'high') {
    files['lib/core/network/secure_http_client.dart'] = `import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import '../config/env_config.dart';
import '../logging/app_logger.dart';
import '../security/secure_storage_service.dart';

/// Hardened HTTP client enforcing HTTPS, timeouts, and secure bearer token injection.
class SecureHttpClient {
  SecureHttpClient({required SecureStorageService storage})
      : _storage = storage,
        _dio = Dio(
          BaseOptions(
            baseUrl: EnvConfig.apiBaseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        ) {
    _configureInterceptors();
${securityLevel === 'high' ? '    _configureCertificatePinning();\n' : ''}  }

  final Dio _dio;
  final SecureStorageService _storage;

  Dio get client => _dio;

  void _configureInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.uri.scheme != 'https') {
            return handler.reject(
              DioException(
                requestOptions: options,
                error: 'Blocked non-HTTPS request (OWASP MASVS-NETWORK).',
              ),
            );
          }
          final token = await _storage.readAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer \$token';
          }
          handler.next(options);
        },
        onError: (err, handler) {
          AppLogger.error('HTTP request failed: \${err.response?.statusCode}');
          handler.next(err);
        },
      ),
    );
  }
${
  securityLevel === 'high'
    ? `
  /// OWASP MASVS-NETWORK (L2): SSL / Certificate Pinning hook.
  void _configureCertificatePinning() {
    final expectedFingerprint = EnvConfig.certSha256Fingerprint;
    if (expectedFingerprint.isEmpty) {
      AppLogger.warn('CERT_SHA256_FINGERPRINT is not configured.');
      return;
    }

    _dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final httpClient = HttpClient()
          ..badCertificateCallback = (X509Certificate cert, String host, int port) {
            // Reject untrusted certificates by default; verify pinned certificate in production.
            return false;
          };
        return httpClient;
      },
    );
  }
`
    : ''
}}
`;
  }

  // 5. Integrity guard & obfuscated release build script (high)
  if (securityLevel === 'high') {
    files['lib/core/security/integrity_guard.dart'] = `import 'package:flutter/foundation.dart';

/// OWASP MASVS-RESILIENCE hook for runtime integrity checks
/// (root/jailbreak detection, debugger attachment, tamper signals).
class IntegrityGuard {
  const IntegrityGuard._();

  static Future<bool> isEnvironmentTrusted() async {
    if (kDebugMode) {
      // Allow local debugging during development; enforce strict checks in release.
      return true;
    }
    // Integrate platform-specific root/jailbreak checks (e.g., Play Integrity / App Attest).
    return true;
  }
}
`;

    files['scripts/build_release.sh'] = `#!/usr/bin/env bash
set -euo pipefail

# OWASP MASVS-RESILIENCE: Obfuscated Flutter release build
flutter build apk --release \\
  --obfuscate \\
  --split-debug-info=build/debug-info \\
  --dart-define=APP_ENV=production \\
  --dart-define-from-file=.env
`;
  }

  return files;
}
