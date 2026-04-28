import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_config.dart';

/// Initialise Supabase (à appeler avant `runApp`).
///
/// Jette une [StateError] si les clés ne sont pas configurées, pour éviter
/// un démarrage silencieux avec des placeholders.
Future<void> initSupabase() async {
  if (!SupabaseConfig.isConfigured ||
      SupabaseConfig.url.contains('YOUR-PROJECT')) {
    throw StateError(
      'Supabase n\'est pas configuré. Renseigne tes clés dans '
      'lib/core/supabase/env.dart ou passe --dart-define=SUPABASE_URL=… '
      '--dart-define=SUPABASE_ANON_KEY=… au lancement.',
    );
  }

  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
    authOptions: const FlutterAuthClientOptions(
      // Garde la session en localStorage (web) / secure storage (mobile).
      authFlowType: AuthFlowType.pkce,
    ),
  );
}

/// Shorthand pour accéder au client.
SupabaseClient get supabase => Supabase.instance.client;
