import 'package:cloud_firestore/cloud_firestore.dart';

class BusRoute {
  final String id;
  final String busName;
  final String busNameBn;
  final List<String> stops;
  final String startPoint;
  final String endPoint;
  final bool isApproved;
  final String createdBy;
  final DateTime createdAt;

  BusRoute({
    required this.id,
    required this.busName,
    this.busNameBn = '',
    required this.stops,
    required this.startPoint,
    required this.endPoint,
    this.isApproved = true,
    this.createdBy = 'admin',
    required this.createdAt,
  });

  List<String> get returnStops => stops.reversed.toList();
  String get returnStart => endPoint;
  String get returnEnd => startPoint;

  factory BusRoute.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BusRoute(
      id: doc.id,
      busName: data['busName'] ?? '',
      busNameBn: data['busNameBn'] ?? '',
      stops: List<String>.from(data['stops'] ?? []),
      startPoint: data['startPoint'] ?? '',
      endPoint: data['endPoint'] ?? '',
      isApproved: data['isApproved'] ?? false,
      createdBy: data['createdBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'busName': busName,
      'busNameBn': busNameBn,
      'stops': stops,
      'startPoint': startPoint,
      'endPoint': endPoint,
      'isApproved': isApproved,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
