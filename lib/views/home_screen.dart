import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_styles.dart';
import 'cuisines.dart';
import '../models/cuisine.dart';
import 'deal_card.dart';
import '../viewmodel/home_viewmodel.dart';
import 'all_deals_screen.dart';
import 'cuisine_deals_screen.dart';
import 'search_results.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomeViewModel(),
      child: const _HomeScreenBody(),
    );
  }
}

class _HomeScreenBody extends StatelessWidget {
  const _HomeScreenBody();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28.0), // wider sides
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Push the city text lower
              const SizedBox(height: 30),

              const Row(
                children: [
                  Icon(Icons.location_on, size: 14, color: Colors.black),
                  SizedBox(width: 4),
                  Text(
                    'Portsmouth',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 4),

              // Main header text
              const Text(
                'Hungry today?',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
              ),

              const SizedBox(height: 16),

              // Search bar
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(35),
                          boxShadow: searchBarShadow,
                        ),
                        child: TextField(
                          onSubmitted: (query) {
                            if (query.trim().isNotEmpty) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SearchResultsScreen(
                                    initialQuery: query.trim(),
                                  ),
                                ),
                              );
                            }
                          },
                          decoration: InputDecoration(
                            hintText: 'Search ...',
                            filled: true,
                            fillColor: cardBackgroundColour,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(35),
                              borderSide: BorderSide.none,
                            ),
                            prefixIcon: const Padding(
                              padding: EdgeInsets.only(left: 8),
                              child: Icon(Icons.search),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () {},
                      style: filterButtonStyle,
                      child: const Icon(Icons.tune),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Cuisines + Sell All
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Cuisines',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const CuisinesDetailScreen(),
                        ),
                      );
                    },
                    child: const Text('See all', style: seeAllStyle),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // read not watch — the StreamBuilder handles reactivity; watch would rebuild the whole Column.
              StreamBuilder<List<Cuisine>>(
                stream: context.read<HomeViewModel>().previewCuisines,
                builder: (context, snapshot) {
                  final cuisines = snapshot.data ?? [];
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: cuisines.map((cuisine) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: OutlinedButton(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    CuisineDealsScreen(cuisine: cuisine),
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: const Color(0xFFD0D0D0),
                              foregroundColor: Colors.black,
                              side: BorderSide.none,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                            child: Text(cuisine.name),
                          ),
                        );
                      }).toList(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 28),

              // Today's picks + see all
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Today's picks",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AllDealsScreen()),
                    ),
                    child: const Text('See all', style: seeAllStyle),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              Expanded(
                child: Consumer<HomeViewModel>(
                  builder: (context, vm, _) {
                    if (vm.isLoading) {
                      return const SizedBox.shrink();
                    }
                    final deals = vm.deals;
                    if (deals.isEmpty) {
                      return const Center(child: Text('No deals found.'));
                    }
                    return ListView.builder(
                      itemCount: deals.length,
                      itemBuilder: (context, index) => DealCard(
                        deal: deals[index],
                        userPosition: vm.userPosition,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
