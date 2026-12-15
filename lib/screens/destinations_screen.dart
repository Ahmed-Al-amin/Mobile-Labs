import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../calibration_store.dart';
import '../models/destination.dart';
import '../state/favorites_cubit.dart';
import '../viewmodels/destinations_view_model.dart';
import '../widgets/animated_favorite_button.dart';
import '../widgets/flag_image.dart';
import 'bucket_list_screen.dart';

class DestinationsScreen extends StatefulWidget {
  const DestinationsScreen({super.key});

  @override
  State<DestinationsScreen> createState() => _DestinationsScreenState();
}

class _DestinationsScreenState extends State<DestinationsScreen> {
  final DestinationsViewModel _viewModel = DestinationsViewModel();
  StreamSubscription<AccelerometerEvent>? _shakeSub;
  List<double> _offsets = [0.0, 0.0, 0.0];
  static const double _shakeThreshold = 4.0;
  DateTime? _lastShake;
  bool _dialogOpen = false;

  @override
  void initState() {
    super.initState();
    _viewModel.load();
    _loadOffsetsAndListen();
  }

  Future<void> _loadOffsetsAndListen() async {
    final offsets = await CalibrationStore.load();
    if (!mounted) return;
    setState(() {
      _offsets = offsets;
    });

    _shakeSub = accelerometerEventStream().listen(
      _onAccelerometerEvent,
      onError: (e) => debugPrint('Accelerometer error: $e'),
    );
  }

  void _onAccelerometerEvent(AccelerometerEvent event) {
    if (_dialogOpen) return;
    if (ModalRoute.of(context)?.isCurrent != true) return;

    final x = event.x - _offsets[0];
    final y = event.y - _offsets[1];
    final z = event.z - _offsets[2];

    final force = sqrt(x * x + y * y + z * z);
    final delta = (force - 9.81).abs();

    if (delta > _shakeThreshold) {
      final now = DateTime.now();
      if (_lastShake != null && now.difference(_lastShake!) < const Duration(seconds: 1)) {
        return;
      }
      _lastShake = now;
      _showShakeDialog();
    }
  }

  void _showShakeDialog() {
    final destinations = _viewModel.destinations;
    if (destinations.isEmpty) return;

    final favorites = context.read<FavoritesCubit>();
    _dialogOpen = true;
    final random = Random();
    Destination? picked = destinations[random.nextInt(destinations.length)];

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (builderContext, setDialogState) {
            return AlertDialog(
              title: const Text('Shake Detected!'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FlagImage(url: picked!.flagUrl),
                  const SizedBox(height: 12),
                  Text(
                    picked!.name,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    final newPicked = destinations[random.nextInt(destinations.length)];
                    setDialogState(() {
                      picked = newPicked;
                    });
                  },
                  child: const Text('Shake again'),
                ),
                TextButton(
                  onPressed: () {
                    if (!favorites.state.contains(picked!.name)) {
                      favorites.toggle(picked!.name);
                    }
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text('Save to Bucket List'),
                ),
              ],
            );
          },
        );
      },
    ).whenComplete(() {
      _dialogOpen = false;
    });
  }

  @override
  void dispose() {
    _shakeSub?.cancel();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _onProfilePressed() async {
    await context.push('/profile');
    if (!mounted) return;
    final offsets = await CalibrationStore.load();
    setState(() {
      _offsets = offsets;
    });
  }

  void _openBucketList() {
    final savedNames = context.read<FavoritesCubit>().state;
    final savedDestinations = _viewModel.destinations
        .where((destination) => savedNames.contains(destination.name))
        .toList();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BucketListScreen(
          savedDestinations: savedDestinations,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Destinations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark),
            onPressed: _openBucketList,
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: _onProfilePressed,
            tooltip: 'My Profile',
          ),
          IconButton(
            icon: const Icon(Icons.groups),
            onPressed: () => context.push('/buddies'),
            tooltip: 'Travel Buddies',
          ),
          IconButton(
            icon: const Icon(Icons.local_cafe),
            onPressed: () => context.push('/cafes'),
            tooltip: 'Nearby Cafés',
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final destinations = _viewModel.destinations;
          if (destinations.isNotEmpty) {
            return SafeArea(
              child: BlocBuilder<FavoritesCubit, Set<String>>(
                builder: (context, favoriteNames) {
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 12,
                    ),
                    itemCount: destinations.length,
                    itemBuilder: (context, index) {
                      final destination = destinations[index];
                      final isFavorite = favoriteNames.contains(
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
                          trailing: AnimatedFavoriteButton(
                            isFavorite: isFavorite,
                            onToggle: () => context
                                .read<FavoritesCubit>()
                                .toggle(destination.name),
                          ),
                        ),
                      );
                    },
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