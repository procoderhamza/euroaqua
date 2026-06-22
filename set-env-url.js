// ── env.dart rewriter ──────────────────────────────────────────
// Usage: node set-env-url.js <backendUrl> <pathToEnvDart>
// Writes a fresh env.dart pointing at the given backend URL.
// Called by deploy-full.bat — no quoting nightmares this way.

const fs = require('fs');

const backendUrl = process.argv[2];
const outPath = process.argv[3];

if (!backendUrl || !outPath) {
  console.error('Usage: node set-env-url.js <backendUrl> <pathToEnvDart>');
  process.exit(1);
}

const content = `// -- EuroAqua environment configuration --
// Backend URL is set automatically by deploy-full.bat.
// Edit BACKEND_URL below to point at your live backend.
//
class EuroAquaEnv {
  static const String backendUrl = String.fromEnvironment(
    'BACKEND_URL',
    defaultValue: '${backendUrl}',
  );

  /// On web, if the host is NOT localhost/127.0.0.1, treat as production.
  static bool get isAdminProdWeb {
    final host = Uri.base.host;
    if (host.isEmpty) return false;
    return !host.contains('localhost') && !host.contains('127.0.0.1');
  }

  /// Returns the backend URL the app should talk to.
  static String get defaultBackendUrl => backendUrl;
}
`;

fs.writeFileSync(outPath, content, 'utf8');
console.log(`[OK] env.dart updated -> ${backendUrl}`);
