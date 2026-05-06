import 'package:flutter/material.dart';
import '../models/deal.dart';
import '../models/place.dart';
import '../repositories/restaurant_repository.dart';
import 'deal_card.dart';

class RestaurantDetailScreen extends StatelessWidget {
  final Place place;

  const RestaurantDetailScreen({super.key, required this.place});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(place.name)),
      body: StreamBuilder<List<Deal>>(
        stream: DealRepository().watchAll(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox.shrink();
          }
          // Client-side filter matching deals that belong to this place by ID.
          final deals = (snapshot.data ?? [])
              .where((d) => d.placeID?.id == place.id)
              .toList();
          if (deals.isEmpty) {
            return const Center(child: Text('No deals found.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            itemCount: deals.length,
            itemBuilder: (context, index) => DealCard(deal: deals[index]),
          );
        },
      ),
    );
  }
}
