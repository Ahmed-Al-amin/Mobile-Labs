import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../models/cafe.dart';

class CafesScreen extends StatefulWidget {
  const CafesScreen({super.key});

  @override
  State<CafesScreen> createState() => _CafesScreenState();
}

class _CafesScreenState extends State<CafesScreen> {
  Position? _position;
  String? _error;
  bool _canOpenSettings = false;
  bool _approximate = false;

  @override
  void initState() {
    super.initState();
    _loadPosition();
  }

  Future<void> _loadPosition() async {
    setState(() {
      _error = null;
      _canOpenSettings = false;
    });

    try {
      final position = await _determinePosition();
      if (!mounted) return;
      final accuracyStatus = await Geolocator.getLocationAccuracy();
      setState(() {
        _position = position;
        _approximate = accuracyStatus == LocationAccuracyStatus.reduced;
      });
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _error = 'Location request timed out. Please try again.';
      });
    } catch (e) {
      if (!mounted) return;
      String errorMessage = e.toString();
      bool canOpen = false;

      if (errorMessage.contains('Location services are disabled')) {
        errorMessage = 'Location services are disabled. Please enable them in settings.';
        canOpen = true;
      } else if (errorMessage.contains('deniedForever') || errorMessage.contains('permanently denied')) {
        errorMessage = 'Location permission permanently denied. Please enable it in app settings.';
        canOpen = true;
      } else if (errorMessage.contains('denied')) {
        errorMessage = 'Location permission denied. Please grant permission to continue.';
      } else {
        errorMessage = 'Failed to get location: $errorMessage';
      }

      setState(() {
        _error = errorMessage;
        _canOpenSettings = canOpen;
      });
    }
  }

  Future<Position> _determinePosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permission denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permission permanently denied (deniedForever).');
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
  }

  double _distanceToCafe(Cafe cafe) {
    if (_position == null) return 0;
    return Geolocator.distanceBetween(
      _position!.latitude,
      _position!.longitude,
      cafe.lat,
      cafe.lng,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nearby Cafés')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_position == null && _error == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadPosition,
                child: const Text('Try again'),
              ),
              if (_canOpenSettings) ...[
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    Geolocator.openLocationSettings();
                    Geolocator.openAppSettings();
                  },
                  child: const Text('Open settings'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    // Position available - build list
    final sortedCafes = List<Cafe>.from(nearbyCafes)
      ..sort((a, b) => _distanceToCafe(a).compareTo(_distanceToCafe(b)));

    return Column(
      children: [
        // GPS accuracy banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'GPS Accuracy: ${_position!.accuracy.toStringAsFixed(0)} m',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
              if (_approximate)
                Text(
                  'Approximate location: Check In needs Precise.',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
        ),
        // Cafés list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: sortedCafes.length,
            itemBuilder: (context, index) {
              final cafe = sortedCafes[index];
              final distanceMeters = _distanceToCafe(cafe);
              final distanceKm = (distanceMeters / 1000).toStringAsFixed(2);
              final canCheckIn = distanceMeters <= 100 && !_approximate;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: const Icon(Icons.local_cafe, color: Colors.brown),
                  title: Text(cafe.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('$distanceKm km away'),
                  trailing: ElevatedButton(
                    onPressed: canCheckIn
                        ? () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Checked in at ${cafe.name}!')),
                            );
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE08D3C),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Check In'),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}