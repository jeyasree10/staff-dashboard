class DischargedPatient {
  final String id;
  final String name;
  final String condition;
  final DateTime admissionTime;
  final DateTime dischargeTime;
  final String outcome; // e.g., "Successful", "Transferred"
  final String summaryReportUrl;

  DischargedPatient({
    required this.id,
    required this.name,
    required this.condition,
    required this.admissionTime,
    required this.dischargeTime,
    required this.outcome,
    required this.summaryReportUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'Patient ID': id,
      'Name': name,
      'Emergency': condition,
      'Admitted': admissionTime.toIso8601String(),
      'Discharged': dischargeTime.toIso8601String(),
      'Outcome': outcome,
      'Report Link': summaryReportUrl,
    };
  }
}
