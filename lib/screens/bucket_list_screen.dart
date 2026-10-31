import 'package:flutter/material.dart';

import '../models/destination.dart';
import '../widgets/flag_image.dart';

class BucketListScreen extends StatelessWidget {
  final List<Destination> savedDestinations;

  const BucketListScreen({
    super.key,
    required this.savedDestinations,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Bucket List')),
      body: SafeArea(
        child: savedDestinations.isEmpty
            ? const Center(child: Text('No saved destinations yet.'))
            : ListView.builder(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 12,
                ),
                itemCount: savedDestinations.length,
                itemBuilder: (context, index) {
                  final d = savedDestinations[index];
                  return Card(
                    elevation: 1,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: FlagImage(url: d.flagUrl),
                      title: Text(
                        d.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${d.capital} • ${d.region} • Pop: ${d.population}',
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
