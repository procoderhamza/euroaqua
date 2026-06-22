// ── EuroAqua environment configuration ─────────────────────────
// This file holds production URLs. Edit these when you deploy.
//
// BACKEND_URL  → Your Render.com backend URL (where the Node API runs)
//                e.g. "https://euroaqua-api.onrender.com"
//
// During local development these default to localhost:4000.

class EuroAquaEnv {
  /// Production backend URL (Render). Change this after you deploy to Render.
  /// Leave as localhost while testing on your own machine.
  static const String backendUrl = String.fromEnvironment(
    'BACKEND_URL',
    defaultValue: 'http://localhost:4000',
  );

  /// Whether we are running on the deployed admin (Netlify).
  /// On web, if the host is NOT localhost, treat as production.
  static bool get isAdminProdWeb {
    bool isWeb = identical(0, 0.0);
    // ignore: unnecessary_null_comparison
    if (Uri.base.host == null) return false;
    return isWeb && !Uri.base.host.contains('localhost') && !Uri.base.host.contains('127.0.0.1');
  }

  /// Resolve the correct backend URL:
  /// - On production web (Netlify) → use the configured BACKEND_URL
  /// - On localhost / mobile → use stored preference or BACKEND_URL default
  static String get defaultBackendUrl {
    if (isAdminProdWeb) {
      return backendUrl;
    }
    return backendUrl;
  }
}
