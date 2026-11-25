import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../viewmodels/destinations_view_model.dart';
import '../widgets/flag_image.dart';
import 'bucket_list_screen.dart';

class DestinationsScreen extends StatefulWidget {
  const DestinationsScreen({super.key});

  @override
  State<DestinationsScreen> createState() => _DestinationsScreenState();
}

class _DestinationsScreenState extends State<DestinationsScreen> {
  final DestinationsViewModel _viewModel = DestinationsViewModel();

  @override
  void initState() {
    super.initState();
    _viewModel.load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Destinations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BucketListScreen(
                    savedDestinations: _viewModel.savedDestinations,
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => context.push('/profile'),
            tooltip: 'My Profile',
          ),
          IconButton(
            icon: const Icon(Icons.groups),
            onPressed: () => context.push('/buddies'),
            tooltip: 'Travel Buddies',
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final destinations = _viewModel.destinations;
          if (destinations.isNotEmpty) {
            return SafeArea(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 12,
                ),
                itemCount: destinations.length,
                itemBuilder: (context, index) {
                  final destination = destinations[index];
                  final isFavorite = _viewModel.favoriteNames.contains(
                    destination.name,
                  );
                  return Card(
                    elevation: 1,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: FlagImage(url: destination.flagUrl),
                      title: Text(
                        destination.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${destination.capital} • ${destination.region} • '
                        'Pop: ${destination.population}',
                      ),
                      trailing: IconButton(
                        onPressed: () =>
                            _viewModel.toggleFavorite(destination.name),
                        icon: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite
                              ? Colors.red
                              : Colors.grey,
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          }

          if (_viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Center(
            child: Text(
              _viewModel.errorMessage ?? 'No destinations available.',
            ),
          );
        },
      ),
    );
  }
}
