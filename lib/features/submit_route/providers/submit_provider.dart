import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_bus_finder/core/constants/firestore_collections.dart';
import 'package:local_bus_finder/features/auth/providers/auth_provider.dart';

class SubmitRouteNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref ref;
  SubmitRouteNotifier(this.ref) : super(const AsyncValue.data(null));

  Future<bool> submitRoute({
    required String busName,
    required List<String> stops,
  }) async {
    if (stops.length < 2) return false;
    state = const AsyncValue.loading();
    try {
      final uid = ref.read(authRepositoryProvider).currentUser?.uid;
      if (uid == null) throw Exception('Not authenticated');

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

      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

final submitRouteProvider =
    StateNotifierProvider<SubmitRouteNotifier, AsyncValue<void>>((ref) {
  return SubmitRouteNotifier(ref);
});
