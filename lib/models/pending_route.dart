import 'package:cloud_firestore/cloud_firestore.dart';

class PendingRoute {
  final String id;
  final String busName;
  final List<String> stops;
  final String startPoint;
  final String endPoint;
  final String status; // "pending" | "approved" | "rejected"
  final String submittedBy;
  final DateTime submittedAt;

  PendingRoute({
    required this.id,
    required this.busName,
    required this.stops,
    required this.startPoint,
    required this.endPoint,
    this.status = 'pending',
    required this.submittedBy,
    required this.submittedAt,
  });

  factory PendingRoute.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PendingRoute(
      id: doc.id,
      busName: data['busName'] ?? '',
      stops: List<String>.from(data['stops'] ?? []),
      startPoint: data['startPoint'] ?? '',
      endPoint: data['endPoint'] ?? '',
      status: data['status'] ?? 'pending',
      submittedBy: data['submittedBy'] ?? '',
      submittedAt: (data['submittedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'busName': busName,
      'stops': stops,
      'startPoint': startPoint,
      'endPoint': endPoint,
      'status': status,
      'submittedBy': submittedBy,
      'submittedAt': FieldValue.serverTimestamp(),
    };
  }
}
