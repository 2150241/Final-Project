import 'package:flutter/material.dart';
import '../models/cuisine.dart';
import '../repositories/cuisine_repository.dart';
import 'cuisine_deals_screen.dart';

class CuisinesDetailScreen extends StatefulWidget {
  const CuisinesDetailScreen({super.key});

  @override
  State<CuisinesDetailScreen> createState() => _CuisinesDetailScreenState();
}

class _CuisinesDetailScreenState extends State<CuisinesDetailScreen> {
  final CuisineRepository _repository = CuisineRepository();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cuisines')),
      body: StreamBuilder<List<Cuisine>>(
        stream: _repository.watchAll(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox.shrink();
          }
          final cuisines = snapshot.data ?? [];
          if (cuisines.isEmpty) {
            return const Center(child: Text('No cuisines found.'));
          }
          return ListView.builder(
            itemCount: cuisines.length,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(cuisines[index].name),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        CuisineDealsScreen(cuisine: cuisines[index]),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
