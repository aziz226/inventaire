import 'env.dart' as env;

/// Configuration Supabase.
///
/// Les valeurs sont lues, par ordre de priorité :
/// 1. `--dart-define=SUPABASE_URL=…` / `--dart-define=SUPABASE_ANON_KEY=…`
/// 2. Constantes du fichier local `env.dart` (git-ignored)
///
/// L'anon key est publique par design — la sécurité repose sur Row Level
/// Security côté Postgres.
class SupabaseConfig {
  SupabaseConfig._();

  static const String _urlFromDefine =
      String.fromEnvironment('SUPABASE_URL');
  static const String _anonKeyFromDefine =
      String.fromEnvironment('SUPABASE_ANON_KEY');

  static String get url =>
      _urlFromDefine.isNotEmpty ? _urlFromDefine : env.supabaseUrl;

  static String get anonKey => _anonKeyFromDefine.isNotEmpty
      ? _anonKeyFromDefine
      : env.supabaseAnonKey;

  static bool get isConfigured =>
      url.isNotEmpty && anonKey.isNotEmpty;
}
