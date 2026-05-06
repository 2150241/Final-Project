import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/deal.dart';

class DealRepository {
  final FirebaseFirestore _db;

  // Optional injection allows a mock db to be passed in tests.
  DealRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  Stream<List<Deal>> watchAll() {
    return _db
        .collection('deals')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Deal.fromFirestore(doc.data(), doc.id))
              .toList(),
        );
  }

  // Streams deals whose expiresAt falls within today's calendar day (midnight to midnight).
  Stream<List<Deal>> watchExpiringToday() {
    final now = DateTime.now();
    // Zero out time component to get exact midnight boundaries.
    final startOfToday = DateTime(now.year, now.month, now.day);
    final startOfTomorrow = startOfToday.add(const Duration(days: 1));

    return _db
        .collection('deals')
        .where('expiresAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfToday))
        .where('expiresAt', isLessThan: Timestamp.fromDate(startOfTomorrow))
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Deal.fromFirestore(doc.data(), doc.id))
              .toList(),
        );
  }

  // Streams all deals that have not yet expired — includes anything expiring later today.
  Stream<List<Deal>> watchActiveIncludingToday() {
    final now = DateTime.now();
    // Zero out time component so deals expiring any time today are included.
    final startOfToday = DateTime(now.year, now.month, now.day);

    return _db
        .collection('deals')
        .where('expiresAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfToday))
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Deal.fromFirestore(doc.data(), doc.id))
              .toList(),
        );
  }
}
