import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:local_bus_finder/core/constants/firestore_collections.dart';
import 'package:local_bus_finder/core/utils/app_logger.dart';
import 'package:local_bus_finder/models/bus_route.dart';

class RouteRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<BusRoute>> getAllRoutes() async {
    AppLogger.firebase('getAllRoutes called');
    try {
      final snapshot = await _firestore
          .collection(FirestoreCollections.routes)
          .where('isApproved', isEqualTo: true)
          .get();
      final routes = snapshot.docs.map((doc) => BusRoute.fromFirestore(doc)).toList();
      AppLogger.firebase('getAllRoutes SUCCESS', data: {'count': routes.length});
      return routes;
    } catch (e, st) {
      AppLogger.error('getAllRoutes FAILED', error: e, stackTrace: st);
      rethrow;
    }
  }

  Future<BusRoute?> getRouteById(String id) async {
    AppLogger.firebase('getRouteById called', data: {'id': id});
    try {
      final doc =
          await _firestore.collection(FirestoreCollections.routes).doc(id).get();
      if (!doc.exists) {
        AppLogger.warning('getRouteById: route not found', data: {'id': id});
        return null;
      }
      AppLogger.firebase('getRouteById SUCCESS', data: {'id': id, 'busName': doc.data()?['busName']});
      return BusRoute.fromFirestore(doc);
    } catch (e, st) {
      AppLogger.error('getRouteById FAILED', error: e, stackTrace: st, data: {'id': id});
      rethrow;
    }
  }

  Future<List<String>> getAllStops() async {
    AppLogger.firebase('getAllStops called');
    try {
      final doc = await _firestore
          .collection(FirestoreCollections.searchIndex)
          .doc(FirestoreCollections.stopsList)
          .get();
      final stops = List<String>.from(doc.data()?['allStops'] ?? []);
      AppLogger.firebase('getAllStops SUCCESS', data: {'count': stops.length});
      return stops;
    } catch (e, st) {
      AppLogger.error('getAllStops FAILED', error: e, stackTrace: st);
      rethrow;
    }
  }
}
