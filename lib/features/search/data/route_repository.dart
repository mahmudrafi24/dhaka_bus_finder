import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:local_bus_finder/core/constants/firestore_collections.dart';
import 'package:local_bus_finder/models/bus_route.dart';

class RouteRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<BusRoute>> getAllRoutes() async {
    final snapshot = await _firestore
        .collection(FirestoreCollections.routes)
        .where('isApproved', isEqualTo: true)
        .get();
    return snapshot.docs.map((doc) => BusRoute.fromFirestore(doc)).toList();
  }

  Future<BusRoute?> getRouteById(String id) async {
    final doc =
        await _firestore.collection(FirestoreCollections.routes).doc(id).get();
    if (!doc.exists) return null;
    return BusRoute.fromFirestore(doc);
  }

  Future<List<String>> getAllStops() async {
    final doc = await _firestore
        .collection(FirestoreCollections.searchIndex)
        .doc(FirestoreCollections.stopsList)
        .get();
    return List<String>.from(doc.data()?['allStops'] ?? []);
  }
}
