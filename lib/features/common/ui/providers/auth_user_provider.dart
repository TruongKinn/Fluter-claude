import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Id of the signed-in user. Synced data reloads when it changes.
final authUserIdProvider = StreamProvider<String?>(
  (ref) => Supabase.instance.client.auth.onAuthStateChange
      .map((state) => state.session?.user.id)
      .distinct(),
);
