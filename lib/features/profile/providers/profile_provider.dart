import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_bus_finder/core/utils/app_logger.dart';
import 'package:local_bus_finder/features/auth/providers/auth_provider.dart';
import 'package:local_bus_finder/models/app_user.dart';

final profileProvider = FutureProvider<AppUser?>((ref) async {
  final authState = ref.watch(authStateProvider);
  var user = authState.valueOrNull;

  // When the auth stream is still loading, check Firebase directly for cached user
  if (user == null && authState.isLoading) {
    final currentUser = ref.read(authRepositoryProvider).currentUser;
    if (currentUser != null) {
      AppLogger.state(
        'profileProvider: auth loading, using cached user',
        data: {'uid': currentUser.uid},
      );
      user = currentUser;
    }
  }

  if (user == null) {
    AppLogger.state('profileProvider: no authenticated user');
    return null;
  }

  AppLogger.state('profileProvider: fetching profile', data: {'uid': user.uid});
  final repo = ref.read(authRepositoryProvider);
  var profile = await repo.getUserProfile(user.uid);

  // User is authenticated but Firestore profile is missing — create it
  if (profile == null) {
    AppLogger.state(
      'profileProvider: profile missing, creating doc',
      data: {'uid': user.uid},
    );
    await repo.ensureUserProfile(user);
    profile = await repo.getUserProfile(user.uid);
  }

  return profile;
});
