import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:local_bus_finder/models/search_history.dart';

class AppUser {
  final String uid;
  final String name;
  final String email;
  final String profileImage;
  final List<SearchHistory> recentSearches;

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.profileImage = '',
    this.recentSearches = const [],
  });

  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final searches = (data['recentSearches'] as List<dynamic>?)
        ?.map((s) => SearchHistory.fromMap(s as Map<String, dynamic>))
        .toList() ?? [];
    return AppUser(
      uid: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      profileImage: data['profileImage'] ?? '',
      recentSearches: searches,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'profileImage': profileImage,
      'recentSearches': recentSearches.map((s) => s.toMap()).toList(),
    };
  }
}
