import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_bus_finder/features/auth/data/auth_repository.dart';
import 'package:local_bus_finder/models/app_user.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository());

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final userProfileProvider = FutureProvider.family<AppUser?, String>((ref, uid) {
  return ref.watch(authRepositoryProvider).getUserProfile(uid);
});
