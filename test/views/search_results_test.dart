import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:up2150241/viewmodel/search_viewmodel.dart';
import 'package:up2150241/views/search_results.dart';

Widget _wrap(Widget child) => MaterialApp(home: child);

void main() {
  group('Search results', () {
    testWidgets('Search results screen shows results matching user input', (
      tester,
    ) async {
      final fakeFirestore = FakeFirebaseFirestore();
      await fakeFirestore.collection('deals').add({
        'dealName': 'Half-price pizza',
        'dealDesc': '50% off',
        'cuisineID': [],
        'mealType': [],
      });

      final vm = SearchViewModel(fakeFirestore);
      await vm.search('pizza');

      await tester.pumpWidget(
        _wrap(SearchResultsScreen(initialQuery: 'pizza', viewModel: vm)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Half-price pizza'), findsOneWidget);
    });
  });
}
