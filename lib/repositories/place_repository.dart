import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/place.dart';

class PlaceRepository {
  final FirebaseFirestore _db;

  // Optional injection allows a mock db to be passed in tests.
  PlaceRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  Stream<List<Place>> watchAll() {
    return _db
        .collection('places')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Place.fromFirestore(doc.data(), doc.id))
              .toList(),
        );
  }
}
