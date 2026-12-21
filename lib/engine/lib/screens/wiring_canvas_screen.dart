import 'package:flutter/material.dart';
import '../engine/circuit_solver.dart';
import '../models/lab_models.dart';

class WiringCanvasScreen extends StatefulWidget {
  const WiringCanvasScreen({super.key});

  @override
  State<WiringCanvasScreen> createState() => _WiringCanvasScreenState();
}

class _WiringCanvasScreenState extends State<WiringCanvasScreen> {
  final List<LabComponent> _components = [
    LabComponent(id: 'l', type: ComponentType.phaseL, label: 'L (فاز)', x: 30, y: 40),
    LabComponent(id: 'n', type: ComponentType.neutralN, label: 'N (نیوتڕاڵ)', x: 250, y: 40),
    LabComponent(id: 'stop', type: ComponentType.stopNc, label: 'STOP (NC)', x: 30, y: 140),
    LabComponent(id: 'fr1', type: ComponentType.overloadFr1, label: 'FR1 (OL)', x: 140, y: 140),
    LabComponent(id: 'start', type: ComponentType.startNo, label: 'START (NO)', x: 30, y: 240),
    LabComponent(id: 'km1', type: ComponentType.contactorKm1, label: 'KM1 (کۆیل)', x: 140, y: 240),
    LabComponent(id: 'g', type: ComponentType.pilotGreen, label: 'لایتی سەوز', x: 250, y: 240),
    LabComponent(id: 'r', type: ComponentType.pilotRed, label: 'لایتی سوور', x: 250, y: 140),
  ];

  final List<WireConnection> _wires = [
    const WireConnection(id: 'w1', fromId: 'l', toId: 'stop'),
    const WireConnection(id: 'w2', fromId: 'stop', toId: 'start'),
    const WireConnection(id: 'w3', fromId: 'start', toId: 'km1'),
    const WireConnection(id: 'w4', fromId: 'km1', toId: 'n'),
    const WireConnection(id: 'w5', fromId: 'km1', toId: 'g'),
    const WireConnection(id: 'w6', fromId: 'g', toId: 'n'),
    const WireConnection(id: 'w7', fromId: 'l', toId: 'r'),
    const WireConnection(id: 'w8', fromId: 'r', toId: 'n'),
  ];

  String? _selectedFromId;
  bool _wireMode = false;

  void _toggleWire(String targetId) {
    final from = _selectedFromId;
    if (from == null) {
      setState(() => _selectedFromId = targetId);
      return;
    }
    if (from == targetId) {
      setState(() => _selectedFromId = null);
      return;
    }
    setState(() {
      final existingIndex = _wires.indexWhere(
        (w) => (w.fromId == from && w.toId == targetId) || (w.fromId == targetId && w.toId == from),
      );
      if (existingIndex >= 0) {
        _wires.removeAt(existingIndex);
      } else {
        _wires.add(WireConnection(
          id: 'w_${DateTime.now().millisecondsSinceEpoch}',
          fromId: from,
          toId: targetId,
        ));
      }
      _selectedFromId = null;
    });
  }

  void _resetFaults() {
    setState(() {
      for (final c in _components) {
        c.pressed = false;
        c.tripped = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final report = CircuitSolver.solve(_components, _wires);
    final byId = {for (final c in _components) c.id: c};

    return Scaffold(
      appBar: AppBar(
        title: const Text('تاقیگەی کۆنتڕۆڵی کلاسیک'),
        actions: [
          IconButton(
            tooltip: 'هێڵکێشانی وایەر',
            icon: Icon(_wireMode ? Icons.cable : Icons.touch_app),
            onPressed: () => setState(() {
              _wireMode = !_wireMode;
              _selectedFromId = null;
            }),
          ),
          IconButton(
            tooltip: 'ڕیسێتی هەڵەکان',
            icon: const Icon(Icons.refresh),
            onPressed: _resetFaults,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: report.shortCircuit
                  ? Colors.red.shade100
                  : report.km1Energized
                      ? Colors.green.shade100
                      : Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: report.shortCircuit
                    ? Colors.red
                    : report.km1Energized
                        ? Colors.green
                        : Colors.blue.shade200,
              ),
            ),
            child: Text(
              report.diagnosis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    CustomPaint(
                      size: Size(constraints.maxWidth, constraints.maxHeight),
                      painter: _WirePainter(
                        components: byId,
                        wires: _wires,
                        shortCircuit: report.shortCircuit,
                      ),
                    ),
                    for (final comp in _components)
                      Positioned(
                        left: comp.x,
                        top: comp.y,
                        child: GestureDetector(
                          onPanUpdate: (d) {
                            if (_wireMode) return;
                            setState(() {
                              comp.x = (comp.x + d.delta.dx).clamp(0, constraints.maxWidth - 110);
                              comp.y = (comp.y + d.delta.dy).clamp(0, constraints.maxHeight - 70);
                            });
                          },
                          onTap: () {
                            if (_wireMode) {
                              _toggleWire(comp.id);
                              return;
                            }
                            setState(() {
                              if (comp.type == ComponentType.startNo) {
                                comp.pressed = !comp.pressed;
                              } else if (comp.type == ComponentType.stopNc) {
                                comp.pressed = !comp.pressed;
                              } else if (comp.type == ComponentType.overloadFr1) {
                                comp.tripped = !comp.tripped;
                              }
                            });
                          },
                          child: _ComponentCard(
                            component: comp,
                            selected: _selectedFromId == comp.id,
                            report: report,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ComponentCard extends StatelessWidget {
  final LabComponent component;
  final bool selected;
  final CircuitReport report;

  const _ComponentCard({
    required this.component,
    required this.selected,
    required this.report,
  });

  @override
  Widget build(BuildContext context) {
    Color accent = const Color(0xFF1565C0);
    String status = '';

    switch (component.type) {
      case ComponentType.phaseL:
        accent = Colors.red.shade700;
        status = '220V';
      case ComponentType.neutralN:
        accent = Colors.blue.shade800;
        status = 'GND/N';
      case ComponentType.stopNc:
        accent = component.pressed ? Colors.orange : Colors.teal;
        status = component.pressed ? 'OPEN' : 'CLOSED';
      case ComponentType.overloadFr1:
        accent = component.tripped ? Colors.red : Colors.indigo;
        status = component.tripped ? 'TRIP' : 'OK';
      case ComponentType.startNo:
        accent = component.pressed ? Colors.green : Colors.grey.shade700;
        status = component.pressed ? 'ON' : 'OFF';
      case ComponentType.contactorKm1:
        accent = report.km1Energized ? Colors.green.shade700 : Colors.blueGrey;
        status = report.km1Energized ? 'ENERGIZED' : 'IDLE';
      case ComponentType.pilotGreen:
        accent = report.greenLampOn ? Colors.green : Colors.grey;
        status = report.greenLampOn ? 'LIT' : 'OFF';
      case ComponentType.pilotRed:
        accent = report.redLampOn ? Colors.red : Colors.grey;
        status = report.redLampOn ? 'LIT' : 'OFF';
    }

    return Container(
      width: 106,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: selected ? Colors.amber.shade700 : accent, width: selected ? 3 : 2),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(component.label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(status, style: TextStyle(fontSize: 10, color: accent, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _WirePainter extends CustomPainter {
  final Map<String, LabComponent> components;
  final List<WireConnection> wires;
  final bool shortCircuit;

  const _WirePainter({
    required this.components,
    required this.wires,
    required this.shortCircuit,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..color = shortCircuit ? Colors.red : const Color(0xFF37474F);

    for (final w in wires) {
      final a = components[w.fromId];
      final b = components[w.toId];
      if (a == null || b == null) continue;
      canvas.drawLine(
        Offset(a.x + 53, a.y + 22),
        Offset(b.x + 53, b.y + 22),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WirePainter oldDelegate) => true;
}
