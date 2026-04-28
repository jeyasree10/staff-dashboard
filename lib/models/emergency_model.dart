import 'package:flutter/material.dart';

enum EmergencyStatus {
  pending,
  accepted,
  dispatched,
  arrived,
  admitted,
  discharged,
  rejected
}

enum Severity {
  critical('CRITICAL', Colors.red),
  high('HIGH', Colors.orange),
  moderate('MODERATE', Colors.yellow),
  low('LOW', Colors.green);

  final String label;
  final Color color;
  const Severity(this.label, this.color);
}

class EmergencyRequest {
  final String id;
  final String patientName;
  final int age;
  final String gender;
  final String bloodGroup;
  final Severity severity;
  final String condition;
  final String previousReportUrl;
  final String? currentVitals; // Added by staff
  final double? requiredOxygen; // Added by staff
  final List<String>? mandatoryReports; // Added by staff
  final String emergencyType;
  final String location;
  final int etaMinutes;
  final EmergencyStatus status;
  final DateTime timestamp;
  final double aiPriorityScore;
  final String? aiSummary;

  EmergencyRequest({
    required this.id,
    required this.patientName,
    required this.emergencyType,
    required this.location,
    required this.age,
    required this.gender,
    required this.bloodGroup,
    required this.severity,
    required this.condition,
    required this.previousReportUrl,
    this.currentVitals,
    this.requiredOxygen,
    this.mandatoryReports,
    required this.etaMinutes,
    this.status = EmergencyStatus.pending,
    required this.timestamp,
    required this.aiPriorityScore,
    this.aiSummary,
  });

  EmergencyRequest copyWith({
    EmergencyStatus? status,
    String? currentVitals,
    double? requiredOxygen,
    List<String>? mandatoryReports,
    String? aiSummary,
  }) {
    return EmergencyRequest(
      id: id,
      patientName: patientName,
      emergencyType: emergencyType,
      location: location,
      age: age,
      gender: gender,
      bloodGroup: bloodGroup,
      severity: severity,
      condition: condition,
      previousReportUrl: previousReportUrl,
      currentVitals: currentVitals ?? this.currentVitals,
      requiredOxygen: requiredOxygen ?? this.requiredOxygen,
      mandatoryReports: mandatoryReports ?? this.mandatoryReports,
      etaMinutes: etaMinutes,
      status: status ?? this.status,
      timestamp: timestamp,
      aiPriorityScore: aiPriorityScore,
      aiSummary: aiSummary ?? this.aiSummary,
    );
  }
}
