import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodel/all_deals_viewmodel.dart';
import 'deal_card.dart';

class AllDealsScreen extends StatelessWidget {
  const AllDealsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AllDealsViewModel(),
      child: Scaffold(
        appBar: AppBar(title: const Text('All Deals')),
        body: Consumer<AllDealsViewModel>(
          builder: (context, vm, _) {
            if (vm.isLoading) {
              return const SizedBox.shrink();
            }
            if (vm.deals.isEmpty) {
              return const Center(child: Text('No active deals found.'));
            }
            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              itemCount: vm.deals.length,
              itemBuilder: (context, index) => DealCard(
                deal: vm.deals[index],
                userPosition: vm.userPosition,
              ),
            );
          },
        ),
      ),
    );
  }
}
