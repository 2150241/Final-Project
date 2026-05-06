import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodel/search_viewmodel.dart';
import 'app_styles.dart';
import 'cuisine_deals_screen.dart';
import 'deal_detail_screen.dart';
import 'restaurant_detail_screen.dart';

class SearchResultsScreen extends StatefulWidget {
  final String initialQuery;
  final SearchViewModel? viewModel;

  const SearchResultsScreen({
    super.key,
    required this.initialQuery,
    this.viewModel,
  });

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  late final SearchViewModel _viewModel;
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _viewModel = widget.viewModel ?? SearchViewModel();
    _controller = TextEditingController(text: widget.initialQuery);
    _viewModel.search(widget.initialQuery);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SearchViewModel>.value(
      value: _viewModel,
      child: Scaffold(
        appBar: AppBar(
          title: TextField(
            controller: _controller,
            onSubmitted: (q) {
              if (q.trim().isNotEmpty) _viewModel.search(q.trim());
            },
            decoration: const InputDecoration(
              hintText: 'Search...',
              border: InputBorder.none,
            ),
          ),
        ),
        body: Consumer<SearchViewModel>(
          builder: (context, vm, _) {
            if (vm.isLoading) {
              return const SizedBox.shrink();
            }
            if (vm.results.isEmpty) {
              return const Center(child: Text('No results found.'));
            }
            return _ResultsList(results: vm.results);
          },
        ),
      ),
    );
  }
}

// Separate widget so Consumer rebuilds only the list body, not the AppBar.
class _ResultsList extends StatelessWidget {
  final SearchResults results;

  const _ResultsList({required this.results});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
      children: [
        if (results.deals.isNotEmpty) ...[
          const Text('Deals', style: heading2),
          const SizedBox(height: 8),
          ...results.deals.map(
            (deal) => GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DealDetailScreen(deal: deal)),
              ),
              child: Card(
                color: cardBackgroundColour,
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        deal.dealName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(deal.dealDesc),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (results.places.isNotEmpty) ...[
          const Text('Places', style: heading2),
          const SizedBox(height: 8),
          ...results.places.map(
            (place) => GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RestaurantDetailScreen(place: place),
                ),
              ),
              child: Card(
                color: cardBackgroundColour,
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        place.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, size: 14, color: starColour),
                          const SizedBox(width: 2),
                          Text(
                            place.ratingAverage.toStringAsFixed(1),
                            style: const TextStyle(color: ratingTextColour),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (results.cuisines.isNotEmpty) ...[
          const Text('Cuisines', style: heading2),
          const SizedBox(height: 8),
          ...results.cuisines.map(
            (cuisine) => GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CuisineDealsScreen(cuisine: cuisine),
                ),
              ),
              child: Card(
                color: cardBackgroundColour,
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    cuisine.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
