import 'package:flutter/material.dart';

class VfdLabScreen extends StatefulWidget {
  const VfdLabScreen({super.key});

  @override
  State<VfdLabScreen> createState() => _VfdLabScreenState();
}

class _VfdLabScreenState extends State<VfdLabScreen> {
  double _freqHz = 50.0;
  double _accelSec = 5.0;
  double _decelSec = 5.0;
  bool _running = false;
  bool _reverse = false;
  bool _fault = false;

  double get _voltageV => _running ? (_freqHz / 50.0) * 400.0 : 0.0;
  double get _rpm => _running ? (_freqHz * 120.0) / 4.0 : 0.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تاقیگەی VFD / ئینڤێرتەر')),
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
                    _fault
                        ? 'دۆخ: FAULT (ئۆڤەرلۆد / هەڵە)'
                        : _running
                            ? 'دۆخ: کارا (${_reverse ? "پێچەوانە REV" : "پێشەوە FWD"})'
                            : 'دۆخ: وەستاو (STOP)',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _fault
                          ? Colors.red
                          : _running
                              ? Colors.green.shade700
                              : Colors.blueGrey,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text('فریکوێنس: ${_freqHz.toStringAsFixed(1)} Hz'),
                  Text('ڤۆڵتیەی دەرچوو: ${_voltageV.toStringAsFixed(0)} V'),
                  Text('خێرایی ماتۆڕ (4-pole): ${_rpm.toStringAsFixed(0)} RPM'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  _sliderRow('Frequency (Hz)', _freqHz, 0, 60, (v) => setState(() => _freqHz = v)),
                  _sliderRow('Accel Time (s)', _accelSec, 1, 30, (v) => setState(() => _accelSec = v)),
                  _sliderRow('Decel Time (s)', _decelSec, 1, 30, (v) => setState(() => _decelSec = v)),
                  SwitchListTile(
                    title: const Text('ئاڕاستەی پێچەوانە (Reverse)'),
                    value: _reverse,
                    onChanged: (v) => setState(() => _reverse = v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: _fault ? null : () => setState(() => _running = true),
                icon: const Icon(Icons.play_arrow),
                label: const Text('RUN'),
              ),
              OutlinedButton.icon(
                onPressed: () => setState(() => _running = false),
                icon: const Icon(Icons.stop),
                label: const Text('STOP'),
              ),
              FilledButton.tonalIcon(
                onPressed: () => setState(() {
                  _fault = !_fault;
                  if (_fault) _running = false;
                }),
                icon: const Icon(Icons.warning_amber),
                label: Text(_fault ? 'RESET FAULT' : 'SIMULATE FAULT'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sliderRow(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ${value.toStringAsFixed(1)}'),
        Slider(value: value, min: min, max: max, onChanged: onChanged),
      ],
    );
  }
}
