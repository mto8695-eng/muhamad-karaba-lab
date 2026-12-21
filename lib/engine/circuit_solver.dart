import '../models/lab_models.dart';

class CircuitSolver {
  static CircuitReport solve(
    List<LabComponent> components,
    List<WireConnection> wires,
  ) {
    final byId = {for (final c in components) c.id: c};

    bool connected(ComponentType a, ComponentType b) {
      for (final w in wires) {
        final c1 = byId[w.fromId];
        final c2 = byId[w.toId];
        if (c1 == null || c2 == null) continue;
        if ((c1.type == a && c2.type == b) || (c1.type == b && c2.type == a)) {
          return true;
        }
      }
      return false;
    }

    LabComponent? firstOf(ComponentType type) {
      for (final c in components) {
        if (c.type == type) return c;
      }
      return null;
    }

    final stop = firstOf(ComponentType.stopNc);
    final overload = firstOf(ComponentType.overloadFr1);
    final start = firstOf(ComponentType.startNo);
    final km1 = firstOf(ComponentType.contactorKm1);

    final hasPhaseSupply = connected(ComponentType.phaseL, ComponentType.stopNc) ||
        connected(ComponentType.phaseL, ComponentType.startNo) ||
        connected(ComponentType.phaseL, ComponentType.pilotRed);

    final hasNeutralReturn = connected(ComponentType.contactorKm1, ComponentType.neutralN) ||
        connected(ComponentType.pilotGreen, ComponentType.neutralN) ||
        connected(ComponentType.pilotRed, ComponentType.neutralN);

    final shortCircuit = connected(ComponentType.phaseL, ComponentType.neutralN);

    final stopHealthy = stop != null && !stop.pressed;
    final overloadHealthy = overload != null && !overload.tripped;
    final startClosed = start != null && start.pressed;

    final hasCoreChain = connected(ComponentType.stopNc, ComponentType.startNo) &&
        connected(ComponentType.startNo, ComponentType.contactorKm1);

    final latchActive = km1 != null &&
        connected(ComponentType.startNo, ComponentType.contactorKm1) &&
        stopHealthy &&
        overloadHealthy &&
        (km1.pressed || startClosed);

    final km1Energized = !shortCircuit &&
        hasPhaseSupply &&
        hasNeutralReturn &&
        stopHealthy &&
        overloadHealthy &&
        hasCoreChain &&
        (startClosed || latchActive);

    if (km1 != null) {
      km1.pressed = km1Energized;
    }

    final greenLampOn = km1Energized && connected(ComponentType.contactorKm1, ComponentType.pilotGreen);
    final redLampOn = !shortCircuit &&
        hasPhaseSupply &&
        hasNeutralReturn &&
        connected(ComponentType.phaseL, ComponentType.pilotRed) &&
        !km1Energized;

    String diagnosis;
    if (shortCircuit) {
      diagnosis = 'شۆرتی ڕاستەوخۆ (L بە N)! دەستبەجێ پەیوەندییەکە لابەرە.';
    } else if (!hasPhaseSupply) {
      diagnosis = 'فاز (L) بە سەرەتای بازنەی کۆنتڕۆڵەوە نەبەستراوە.';
    } else if (!overloadHealthy) {
      diagnosis = 'ئۆڤەرلۆد (FR1) تێکچووە/ترایپ بووە؛ Reset بکە.';
    } else if (!stopHealthy) {
      diagnosis = 'دوگمەی STOP (NC) کراوەیە؛ بازنە وەستاوە.';
    } else if (!hasNeutralReturn) {
      diagnosis = 'گەڕانەوەی نیوتڕاڵ (N) بۆ کۆیل یان لایتەکان تەواو نییە.';
    } else if (km1Energized) {
      diagnosis = 'کۆنتاکتەری KM1 چالاکە و Holding/Latch کار دەکات.';
    } else {
      diagnosis = 'بازنە ئامادەیە؛ START (NO) داگرە بۆ کارپێکردنی KM1.';
    }

    return CircuitReport(
      hasPhaseSupply: hasPhaseSupply,
      hasNeutralReturn: hasNeutralReturn,
      stopHealthy: stopHealthy,
      overloadHealthy: overloadHealthy,
      startClosed: startClosed,
      latchActive: latchActive,
      km1Energized: km1Energized,
      greenLampOn: greenLampOn,
      redLampOn: redLampOn,
      shortCircuit: shortCircuit,
      diagnosis: diagnosis,
    );
  }
}
