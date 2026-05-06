import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:up2150241/repositories/place_repository.dart';
import 'package:up2150241/repositories/restaurant_repository.dart';

void main() {
  group('JSON parsing test', () {
    test('Deal is parsed correctly from Firestore', () async {
      final fakeFirestore = FakeFirebaseFirestore();
      await fakeFirestore.collection('deals').add({
        'dealName': 'Half-price pizza',
        'dealDesc': '50% off all pizzas on Tuesdays',
        'expiresAt': Timestamp.fromDate(
          DateTime.now().add(const Duration(hours: 1)),
        ),
        'cuisineID': [],
        'mealType': [],
      });

      final repo = DealRepository(db: fakeFirestore);
      final deals = await repo.watchAll().first;

      expect(deals, hasLength(1));
      expect(deals.first.dealName, 'Half-price pizza');
      expect(deals.first.dealDesc, '50% off all pizzas on Tuesdays');
      expect(deals.first.expiresAt, isNotNull);
    });

    test(
      'Place is parsed correctly with ratingAverage from Firestore',
      () async {
        final fakeFirestore = FakeFirebaseFirestore();
        await fakeFirestore.collection('places').add({
          'name': 'Pizza Palace',
          'ratingAverage': 4.5,
          'ratingCount': 120,
          'cuisineID': [],
        });

        final repo = PlaceRepository(db: fakeFirestore);
        final places = await repo.watchAll().first;

        expect(places.first.name, 'Pizza Palace');
        expect(places.first.ratingAverage, 4.5);
        expect(places.first.ratingCount, 120);
      },
    );
  });
}
