import 'package:flutter/material.dart';

class PlcLabScreen extends StatefulWidget {
  const PlcLabScreen({super.key});

  @override
  State<PlcLabScreen> createState() => _PlcLabScreenState();
}

class _PlcLabScreenState extends State<PlcLabScreen> {
  bool _i0StopNc = true; // NC normally closed
  bool _i1StartNo = false;
  bool _i2OverloadNc = true; // NC normally closed
  bool _q0Motor = false;
  bool _q1Alarm = false;
  int _timerSec = 0;

  void _scanCycle() {
    setState(() {
      final startCondition = (_q0Motor || _i1StartNo) && _i0StopNc && _i2OverloadNc;
      _q0Motor = startCondition;
      _q1Alarm = !_i2OverloadNc;
      if (_q0Motor) {
        _timerSec = (_timerSec + 1).clamp(0, 999);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تاقیگەی PLC (Ladder Logic)')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Rung 001 — Latch / Start-Stop Motor',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '---| ${_i0StopNc ? "I0.0" : "/I0.0/"} |---'
                    '---| ${_i2OverloadNc ? "I0.2" : "/I0.2/"} |---'
                    '---| ${_i1StartNo ? "(I0.1)" : "I0.1"} |---'
                    '---( ${_q0Motor ? "Q0.0 ON" : "Q0.0"} )---',
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  Text('Timer T1 (TON): ${_timerSec}s'),
                  Text(
                    _q1Alarm ? 'ئاگاداری: Q0.1 ALARM چالاکە!' : 'دۆخی ئاگاداری: ئاسایی',
                    style: TextStyle(
                      color: _q1Alarm ? Colors.red : Colors.green.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('I0.0 — STOP (NC)'),
                  value: _i0StopNc,
                  onChanged: (v) {
                    setState(() => _i0StopNc = v);
                    _scanCycle();
                  },
                ),
                SwitchListTile(
                  title: const Text('I0.1 — START (NO)'),
                  value: _i1StartNo,
                  onChanged: (v) {
                    setState(() => _i1StartNo = v);
                    _scanCycle();
                  },
                ),
                SwitchListTile(
                  title: const Text('I0.2 — Overload OK (NC)'),
                  value: _i2OverloadNc,
                  onChanged: (v) {
                    setState(() => _i2OverloadNc = v);
                    _scanCycle();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            children: [
              FilledButton.icon(
                onPressed: _scanCycle,
                icon: const Icon(Icons.sync),
                label: const Text('Scan Cycle (+1s)'),
              ),
              OutlinedButton.icon(
                onPressed: () => setState(() {
                  _i0StopNc = true;
                  _i1StartNo = false;
                  _i2OverloadNc = true;
                  _q0Motor = false;
                  _q1Alarm = false;
                  _timerSec = 0;
                }),
                icon: const Icon(Icons.restart_alt),
                label: const Text('Reset PLC'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
