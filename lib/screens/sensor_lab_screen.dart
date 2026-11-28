import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../calibration_store.dart';

class SensorLabScreen extends StatefulWidget {
  const SensorLabScreen({super.key});

  @override
  State<SensorLabScreen> createState() => _SensorLabScreenState();
}

class _SensorLabScreenState extends State<SensorLabScreen> {
  List<double> _offsets = [0.0, 0.0, 0.0];
  bool _calibrating = false;
  late final Stream<AccelerometerEvent> _accelStream;

  @override
  void initState() {
    super.initState();
    _accelStream = accelerometerEventStream();
    _loadOffsets();
  }

  Future<void> _loadOffsets() async {
    final offsets = await CalibrationStore.load();
    if (!mounted) return;
    setState(() {
      _offsets = offsets;
    });
  }

  Future<void> _calibrate() async {
    setState(() => _calibrating = true);

    try {
      final events = await _accelStream
          .take(50)
          .toList()
          .timeout(const Duration(seconds: 5));

      if (events.length < 50) {
        throw TimeoutException('Not enough samples collected');
      }

      double sumX = 0.0;
      double sumY = 0.0;
      double sumZ = 0.0;

      for (final event in events) {
        sumX += event.x;
        sumY += event.y;
        sumZ += event.z;
      }

      final avgX = sumX / events.length;
      final avgY = sumY / events.length;
      final avgZ = sumZ / events.length;

      final offsets = [
        avgX - 0.0,
        avgY - 0.0,
        avgZ - 9.81,
      ];

      await CalibrationStore.save(offsets);

      if (!mounted) return;
      setState(() {
        _offsets = offsets;
        _calibrating = false;
      });
    } on TimeoutException {
      if (!mounted) return;
      setState(() => _calibrating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Calibration timed out: no sensor data arrived. '
            'Ensure you are on a physical device or have sensor simulation enabled.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _calibrating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Calibration failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sensor Lab')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Accelerometer',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            StreamBuilder<AccelerometerEvent>(
              stream: _accelStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Text('Waiting for accelerometer data...');
                }
                final event = snapshot.data!;
                final calibratedX = event.x - _offsets[0];
                final calibratedY = event.y - _offsets[1];
                final calibratedZ = event.z - _offsets[2];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('X: ${calibratedX.toStringAsFixed(2)}'),
                    Text('Y: ${calibratedY.toStringAsFixed(2)}'),
                    Text('Z: ${calibratedZ.toStringAsFixed(2)}'),
                    const SizedBox(height: 12),
                    const Text(
                      'Current Calibration Offsets:',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    Text('X: ${_offsets[0].toStringAsFixed(2)}'),
                    Text('Y: ${_offsets[1].toStringAsFixed(2)}'),
                    Text('Z: ${_offsets[2].toStringAsFixed(2)}'),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            const Text(
              'Gyroscope',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            StreamBuilder<GyroscopeEvent>(
              stream: gyroscopeEventStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Text('Waiting for gyroscope data...');
                }
                final event = snapshot.data!;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('X: ${event.x.toStringAsFixed(2)}'),
                    Text('Y: ${event.y.toStringAsFixed(2)}'),
                    Text('Z: ${event.z.toStringAsFixed(2)}'),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _calibrating ? null : _calibrate,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE08D3C),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: _calibrating
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Calibrate Sensors',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}