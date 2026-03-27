import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_bus_finder/features/auth/providers/auth_provider.dart';
import 'package:local_bus_finder/models/app_user.dart';

final profileProvider = FutureProvider<AppUser?>((ref) async {
  final authState = ref.watch(authStateProvider);
  final user = authState.valueOrNull;
  if (user == null) return null;
  return ref.watch(authRepositoryProvider).getUserProfile(user.uid);
});
