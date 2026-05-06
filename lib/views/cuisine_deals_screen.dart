import 'package:flutter/material.dart';
import '../models/cuisine.dart';
import '../models/deal.dart';
import '../repositories/restaurant_repository.dart';
import '../utils/location_helper.dart';
import 'deal_card.dart';

class CuisineDealsScreen extends StatelessWidget {
  final Cuisine cuisine;

  const CuisineDealsScreen({super.key, required this.cuisine});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(cuisine.name)),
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
              .where((d) => d.cuisineID.any((ref) => ref.id == cuisine.id))
              .toList();
          if (deals.isEmpty) {
            return const Center(
              child: Text('No deals found.'),
            );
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
