import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/meal_type.dart';

class MealTypeRepository {
  final FirebaseFirestore _db;

  // Optional injection allows a mock db to be passed in tests.
  MealTypeRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  Stream<List<MealType>> watchAll() {
    return _db
        .collection('mealTypes')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => MealType.fromFirestore(doc.data(), doc.id))
              .toList(),
        );
  }
}
