import 'package:flutter/material.dart';
import '../models/deal.dart';
import '../models/meal_type.dart';
import '../repositories/restaurant_repository.dart';
import '../utils/location_helper.dart';
import 'deal_card.dart';

class MealTypeDealsScreen extends StatelessWidget {
  final MealType mealType;

  const MealTypeDealsScreen({super.key, required this.mealType});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(mealType.name)),
      body: StreamBuilder<List<Deal>>(
        stream: DealRepository().watchAll(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox.shrink();
          }
          // Client-side filter — Firestore cannot query array-of-references directly.
          final deals = (snapshot.data ?? [])
              .where((d) => d.mealType.any((ref) => ref.id == mealType.id))
              .toList();
          if (deals.isEmpty) {
            return const Center(child: Text('No deals found.'));
          }
          // Resolves user position so DealCard can show distance; null if permission denied.
          return FutureBuilder<LocationData?>(
            future: fetchPosition(),
            builder: (context, posSnapshot) => ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              itemCount: deals.length,
              itemBuilder: (context, index) => DealCard(
                deal: deals[index],
                userPosition: posSnapshot.data,
              ),
            ),
          );
        },
      ),
    );
  }
}
