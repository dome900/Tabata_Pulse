/// File commentato per spiegare la logica base Flutter.
class TabataProfile {
  const TabataProfile({
    required this.workSeconds,
    required this.restSeconds,
    required this.rounds,
    required this.cycles,
  });

  final int workSeconds;
  final int restSeconds;
  final int rounds;
  final int cycles;

  int get totalSeconds => (workSeconds + restSeconds) * rounds * cycles;

  TabataProfile copyWith({
    int? workSeconds,
    int? restSeconds,
    int? rounds,
    int? cycles,
  }) {
    return TabataProfile(
      workSeconds: workSeconds ?? this.workSeconds,
      restSeconds: restSeconds ?? this.restSeconds,
      rounds: rounds ?? this.rounds,
      cycles: cycles ?? this.cycles,
    );
  }

  Map<String, Object?> toMap() => {
        'work_seconds': workSeconds,
        'rest_seconds': restSeconds,
        'rounds': rounds,
        'cycles': cycles,
      };

  factory TabataProfile.fromMap(Map<String, Object?> map) {
    return TabataProfile(
      workSeconds: map['work_seconds'] as int,
      restSeconds: map['rest_seconds'] as int,
      rounds: map['rounds'] as int,
      cycles: map['cycles'] as int,
    );
  }

  static const defaults = TabataProfile(
    workSeconds: 20,
    restSeconds: 10,
    rounds: 8,
    cycles: 1,
  );
}
