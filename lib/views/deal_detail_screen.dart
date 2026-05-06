import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/deal.dart';
import 'app_styles.dart';
import 'deal_card.dart';

class DealDetailScreen extends StatelessWidget {
  final Deal deal;

  const DealDetailScreen({super.key, required this.deal});

  String _formatDate(Timestamp timestamp) {
    final dt = timestamp.toDate();
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${dt.day}/${dt.month}/${dt.year} @ $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(deal.dealName)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Resolves place name from a DocumentReference for the detail heading.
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
                      return Text(header, style: heading1);
                    },
                  )
                : Text(deal.dealName, style: heading1),
            if (deal.expiresAt != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    const Icon(Icons.access_time, size: 14),
                    const SizedBox(width: 4),
                    Text('Expires ${_formatDate(deal.expiresAt!)}'),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(deal.dealDesc),
            ),
            if (deal.cuisineID.isNotEmpty || deal.mealType.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ...deal.cuisineID.map((ref) => CuisineChip(ref: ref)),
                    ...deal.mealType.map((ref) => MealTypeChip(ref: ref)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
