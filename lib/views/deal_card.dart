import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:location/location.dart';
import '../models/cuisine.dart';
import '../models/deal.dart';
import '../models/meal_type.dart';
import 'app_styles.dart';
import 'cuisine_deals_screen.dart';
import 'deal_detail_screen.dart';
import 'meal_type_deals_screen.dart';

// Haversine formula — computes great-circle distance in miles between two coordinates.
double _distanceMiles(double lat1, double lon1, double lat2, double lon2) {
  const r = 3958.8;
  final dLat = (lat2 - lat1) * pi / 180;
  final dLon = (lon2 - lon1) * pi / 180;
  final a =
      sin(dLat / 2) * sin(dLat / 2) +
      cos(lat1 * pi / 180) *
          cos(lat2 * pi / 180) *
          sin(dLon / 2) *
          sin(dLon / 2);
  return r * 2 * atan2(sqrt(a), sqrt(1 - a));
}

class DealCard extends StatelessWidget {
  final Deal deal;
  final LocationData? userPosition;

  const DealCard({super.key, required this.deal, this.userPosition});

  String _formatDate(Timestamp timestamp) {
    final dt = timestamp.toDate();
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${dt.day}/${dt.month}/${dt.year} @ $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DealDetailScreen(deal: deal)),
      ),
      child: Card(
        color: cardBackgroundColour,
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Resolves place name from a DocumentReference; Firestore SDK caches the document.
              deal.placeID != null
                  ? FutureBuilder<DocumentSnapshot>(
                      future: deal.placeID!.get(),
                      builder: (context, snapshot) {
                        final data =
                            snapshot.data?.data() as Map<String, dynamic>?;
                        final placeName = data?['name'] as String? ?? '';
                        final header = placeName.isNotEmpty
                            ? '$placeName - ${deal.dealName}'
                            : deal.dealName;
                        return Text(header, style: cardTitleStyle);
                      },
                    )
                  : Text(deal.dealName, style: cardTitleStyle),
              const SizedBox(height: 4),
              Text(deal.dealDesc),
              const SizedBox(height: 8),
              if (deal.expiresAt != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.access_time, size: 14),
                      const SizedBox(width: 4),
                      Text('Expires ${_formatDate(deal.expiresAt!)}'),
                    ],
                  ),
                ),
              // Reuses the cached place document to read the GeoPoint and compute distance.
              if (deal.placeID != null && userPosition != null)
                FutureBuilder<DocumentSnapshot>(
                  future: deal.placeID!.get(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const SizedBox.shrink();
                    final geo =
                        (snapshot.data!.data()
                                as Map<String, dynamic>?)?['location']
                            as GeoPoint?;
                    if (geo == null) return const SizedBox.shrink();
                    final miles = _distanceMiles(
                      userPosition!.latitude!,
                      userPosition!.longitude!,
                      geo.latitude,
                      geo.longitude,
                    ).toStringAsFixed(1);
                    return Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          const Icon(Icons.place, size: 14),
                          const SizedBox(width: 4),
                          Text('$miles miles away'),
                        ],
                      ),
                    );
                  },
                ),
              if (deal.cuisineID.isNotEmpty || deal.mealType.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ...deal.cuisineID.map((ref) => CuisineChip(ref: ref)),
                    ...deal.mealType.map((ref) => MealTypeChip(ref: ref)),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// Resolves a cuisine DocumentReference lazily and navigates to its deals screen on tap.
class CuisineChip extends StatelessWidget {
  final DocumentReference ref;

  const CuisineChip({super.key, required this.ref});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: ref.get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final data = snapshot.data!.data() as Map<String, dynamic>?;
        if (data == null) return const SizedBox.shrink();
        final cuisine = Cuisine.fromFirestore(data, ref.id);
        return OutlinedButton(
          style: tagButtonStyle,
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CuisineDealsScreen(cuisine: cuisine),
            ),
          ),
          child: Text(cuisine.name.toLowerCase()),
        );
      },
    );
  }
}

// Resolves a meal type DocumentReference lazily and navigates to its deals screen on tap.
class MealTypeChip extends StatelessWidget {
  final DocumentReference ref;

  const MealTypeChip({super.key, required this.ref});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: ref.get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final data = snapshot.data!.data() as Map<String, dynamic>?;
        if (data == null) return const SizedBox.shrink();
        final mealType = MealType.fromFirestore(data, ref.id);
        return OutlinedButton(
          style: tagButtonStyle,
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MealTypeDealsScreen(mealType: mealType),
            ),
          ),
          child: Text(mealType.name.toLowerCase()),
        );
      },
    );
  }
}
