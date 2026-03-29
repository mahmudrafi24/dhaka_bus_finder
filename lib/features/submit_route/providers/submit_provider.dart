import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_bus_finder/core/constants/firestore_collections.dart';
import 'package:local_bus_finder/core/utils/app_logger.dart';
import 'package:local_bus_finder/features/auth/providers/auth_provider.dart';

class SubmitRouteNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref ref;
  SubmitRouteNotifier(this.ref) : super(const AsyncValue.data(null));

  Future<bool> submitRoute({
    required String busName,
    required List<String> stops,
  }) async {
    AppLogger.firebase('submitRoute called', data: {'busName': busName, 'stopsCount': stops.length});
    if (stops.length < 2) {
      AppLogger.warning('submitRoute rejected: less than 2 stops', data: {'stopsCount': stops.length});
      return false;
    }
    state = const AsyncValue.loading();
    try {
      final uid = ref.read(authRepositoryProvider).currentUser?.uid;
      if (uid == null) {
        AppLogger.error('submitRoute FAILED: user not authenticated');
        throw Exception('Not authenticated');
      }

      await FirebaseFirestore.instance
          .collection(FirestoreCollections.pendingRoutes)
          .add({
        'busName': busName,
        'stops': stops,
        'startPoint': stops.first,
        'endPoint': stops.last,
        'status': 'pending',
        'submittedBy': uid,
        'submittedAt': FieldValue.serverTimestamp(),
      });

      AppLogger.firebase('submitRoute SUCCESS', data: {
        'busName': busName,
        'stopsCount': stops.length,
        'uid': uid,
      });
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      AppLogger.error('submitRoute FAILED', error: e, stackTrace: st);
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

final submitRouteProvider =
    StateNotifierProvider<SubmitRouteNotifier, AsyncValue<void>>((ref) {
  return SubmitRouteNotifier(ref);
});
