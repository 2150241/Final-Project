import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:location/location.dart';
import 'package:up2150241/models/deal.dart';
import 'package:up2150241/views/deal_card.dart';

Widget _wrap(Widget child) => MaterialApp(home: child);

final _deal = Deal(
  id: 'test-deal',
  dealName: 'Half-price pizza',
  dealDesc: '50% off all pizzas',
  cuisineID: [],
  mealType: [],
  expiresAt: Timestamp.fromDate(DateTime(2026, 5, 6, 18, 0)),
);

void main() {
  group('DealCard widget', () {
    testWidgets('DealCard displays deal name and description', (tester) async {
      await tester.pumpWidget(_wrap(DealCard(deal: _deal)));
      expect(find.text('Half-price pizza'), findsOneWidget);
      expect(find.text('50% off all pizzas'), findsOneWidget);
    });

    testWidgets('DealCard displays distance when userPosition is provided', (
      tester,
    ) async {
      final fakeFirestore = FakeFirebaseFirestore();
      await fakeFirestore.collection('places').doc('place1').set({
        'name': 'Pizza Palace',
        'location': const GeoPoint(50.8100, -1.0800),
        'cuisineID': [],
      });

      final dealWithPlace = Deal(
        id: 'test-deal-place',
        dealName: 'Half-price pizza',
        dealDesc: '50% off all pizzas',
        cuisineID: [],
        mealType: [],
        placeID: fakeFirestore.collection('places').doc('place1'),
      );

      final locationData = LocationData.fromMap({
        'latitude': 50.8198,
        'longitude': -1.0880,
        'accuracy': 10.0,
      });

      await tester.pumpWidget(
        _wrap(DealCard(deal: dealWithPlace, userPosition: locationData)),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('miles away'), findsOneWidget);
    });
  });
}
