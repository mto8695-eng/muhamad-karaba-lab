enum ComponentType {
  phaseL,
  neutralN,
  startNo,
  stopNc,
  contactorKm1,
  overloadFr1,
  pilotGreen,
  pilotRed,
}

class LabComponent {
  final String id;
  final ComponentType type;
  final String label;
  double x;
  double y;
  bool pressed;
  bool tripped;

  LabComponent({
    required this.id,
    required this.type,
    required this.label,
    required this.x,
    required this.y,
    this.pressed = false,
    this.tripped = false,
  });
}

class WireConnection {
  final String id;
  final String fromId;
  final String toId;

  const WireConnection({
    required this.id,
    required this.fromId,
    required this.toId,
  });
}

class CircuitReport {
  final bool hasPhaseSupply;
  final bool hasNeutralReturn;
  final bool stopHealthy;
  final bool overloadHealthy;
  final bool startClosed;
  final bool latchActive;
  final bool km1Energized;
  final bool greenLampOn;
  final bool redLampOn;
  final bool shortCircuit;
  final String diagnosis;

  const CircuitReport({
    required this.hasPhaseSupply,
    required this.hasNeutralReturn,
    required this.stopHealthy,
    required this.overloadHealthy,
    required this.startClosed,
    required this.latchActive,
    required this.km1Energized,
    required this.greenLampOn,
    required this.redLampOn,
    required this.shortCircuit,
    required this.diagnosis,
  });
}
