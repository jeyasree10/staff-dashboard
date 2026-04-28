enum Severity {
  critical('CRITICAL'),
  high('HIGH'),
  moderate('MODERATE'),
  low('LOW');

  final String label;
  const Severity(this.label);
}

class Patient {
  final String id;
  final Severity severity;
  final double aiConfidence;
  final String condition;
  final String gender;
  final int age;
  final String bloodGroup;
  final String ambulanceId;
  final String assignedBed;
  final String assignedDoctor;
  final bool oxygenRequired;
  final int etaMinutes;
  final bool isPrepared;

  Patient({
    required this.id,
    required this.severity,
    required this.aiConfidence,
    required this.condition,
    required this.gender,
    required this.age,
    required this.bloodGroup,
    required this.ambulanceId,
    required this.assignedBed,
    required this.assignedDoctor,
    required this.oxygenRequired,
    required this.etaMinutes,
    this.isPrepared = false,
  });

  Patient copyWith({bool? isPrepared}) {
    return Patient(
      id: id,
      severity: severity,
      aiConfidence: aiConfidence,
      condition: condition,
      gender: gender,
      age: age,
      bloodGroup: bloodGroup,
      ambulanceId: ambulanceId,
      assignedBed: assignedBed,
      assignedDoctor: assignedDoctor,
      oxygenRequired: oxygenRequired,
      etaMinutes: etaMinutes,
      isPrepared: isPrepared ?? this.isPrepared,
    );
  }
}
