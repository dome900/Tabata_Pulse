/// File commentato per spiegare la logica base Flutter.
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../settings/domain/tabata_profile.dart';
import '../domain/tabata_phase.dart';

class TabataController extends ChangeNotifier {
  Timer? _ticker;

  TabataProfile profile = TabataProfile.defaults;
  TabataPhase phase = TabataPhase.work;
  int remainingSeconds = TabataProfile.defaults.workSeconds;
  int currentRound = 1;
  int currentCycle = 1;
  bool isRunning = false;

  void updateProfile(TabataProfile newProfile) {
    profile = newProfile;
    reset();
  }

  void toggle() {
    if (isRunning) {
      _stop();
      return;
    }

    isRunning = true;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    notifyListeners();
  }

  void reset() {
    _stop();
    phase = TabataPhase.work;
    remainingSeconds = profile.workSeconds;
    currentRound = 1;
    currentCycle = 1;
    notifyListeners();
  }

  void _tick() {
    if (remainingSeconds > 0) {
      remainingSeconds--;
      notifyListeners();
      return;
    }

    if (phase == TabataPhase.work) {
      phase = TabataPhase.rest;
      remainingSeconds = profile.restSeconds;
      notifyListeners();
      return;
    }

    if (currentRound < profile.rounds) {
      currentRound++;
      phase = TabataPhase.work;
      remainingSeconds = profile.workSeconds;
      notifyListeners();
      return;
    }

    if (currentCycle < profile.cycles) {
      currentCycle++;
      currentRound = 1;
      phase = TabataPhase.work;
      remainingSeconds = profile.workSeconds;
      notifyListeners();
      return;
    }

    phase = TabataPhase.completed;
    _stop();
    notifyListeners();
  }

  void _stop() {
    isRunning = false;
    _ticker?.cancel();
    _ticker = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }
}
