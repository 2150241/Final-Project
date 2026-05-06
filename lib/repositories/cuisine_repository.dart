import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cuisine.dart';

class CuisineRepository {
  final FirebaseFirestore _db;

  // Optional injection allows a mock db to be passed in tests.
  CuisineRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  Stream<List<Cuisine>> watchAll() {
    return _db
        .collection('cuisines')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Cuisine.fromFirestore(doc.data(), doc.id))
              .toList(),
        );
  }
}
