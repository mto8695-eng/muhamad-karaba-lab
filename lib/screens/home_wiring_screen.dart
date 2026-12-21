import 'package:flutter/material.dart';

class HomeWiringScreen extends StatefulWidget {
  const HomeWiringScreen({super.key});

  @override
  State<HomeWiringScreen> createState() => _HomeWiringScreenState();
}

class _HomeWiringScreenState extends State<HomeWiringScreen> {
  bool _mainBreaker = true;
  bool _rcdHealthy = true;
  bool _socketLoad = false;
  bool _lightingOn = true;
  double _currentAmps = 6.5;

  void _recalc() {
    setState(() {
      if (!_mainBreaker || !_rcdHealthy) {
        _currentAmps = 0.0;
        return;
      }
      double amps = 0.0;
      if (_lightingOn) amps += 2.0;
      if (_socketLoad) amps += 12.5;
      _currentAmps = amps;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tripEarthLeak = !_rcdHealthy;
    final statusText = !_mainBreaker
        ? 'سەرەکی (Main Breaker) کوژاوەتەوە'
        : tripEarthLeak
            ? 'RCD / Earth Leakage ترایپ بووە! لێکەوتنی کارەبا هەیە'
            : 'تۆڕی کارەبای ماڵان جێگیر و سەلامەتە';

    return Scaffold(
      appBar: AppBar(title: const Text('تاقیگەی کارەبای ماڵان')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: (!_mainBreaker || tripEarthLeak) ? Colors.red : Colors.green.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('تەوژمی ڕاکێشراو: ${_currentAmps.toStringAsFixed(1)} A'),
                  Text('بەهای نزیکەیی توانا: ${(_currentAmps * 220).toStringAsFixed(0)} W'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('برێکەری سەرەکی (MCB 32A)'),
                  value: _mainBreaker,
                  onChanged: (v) {
                    _mainBreaker = v;
                    _recalc();
                  },
                ),
                SwitchListTile(
                  title: const Text('RCD / ئێرث لیکیج (30mA) ساغە'),
                  value: _rcdHealthy,
                  onChanged: (v) {
                    _rcdHealthy = v;
                    _recalc();
                  },
                ),
                SwitchListTile(
                  title: const Text('ڕووناکی ژوورەکان (Lighting)'),
                  value: _lightingOn,
                  onChanged: (v) {
                    _lightingOn = v;
                    _recalc();
                  },
                ),
                SwitchListTile(
                  title: const Text('بارێکی قورس لە پلاک (Heater / Oven)'),
                  value: _socketLoad,
                  onChanged: (v) {
                    _socketLoad = v;
                    _recalc();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            children: [
              FilledButton.tonalIcon(
                onPressed: () {
                  _rcdHealthy = false;
                  _recalc();
                },
                icon: const Icon(Icons.bolt),
                label: const Text('تاقیکردنەوەی لێکەوتن (Earth Fault)'),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  _mainBreaker = true;
                  _rcdHealthy = true;
                  _socketLoad = false;
                  _lightingOn = true;
                  _recalc();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Reset Panel'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
