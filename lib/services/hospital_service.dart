import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import '../models/emergency_model.dart';

class HospitalService extends ChangeNotifier {
  List<EmergencyRequest> _requests = [];
  List<dynamic> _reports = [];
  Timer? _timer;

  List<EmergencyRequest> get requests => _requests.where((r) => r.status != EmergencyStatus.discharged && r.status != EmergencyStatus.rejected).toList();
  List<EmergencyRequest> get allEmergencies => _requests;
  List<dynamic> get reports => _reports;

  HospitalService() {
    _startPolling();
  }

  void _startPolling() {
    _fetchEmergencies();
    _fetchReports();
    _timer = Timer.periodic(const Duration(seconds: 2), (timer) {
      _fetchEmergencies();
      _fetchReports();
    });
  }

  Future<void> _fetchReports() async {
    try {
      final response = await http.get(Uri.parse('http://localhost:3000/reports'));
      if (response.statusCode == 200) {
        _reports = json.decode(response.body);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Fetch reports error: $e");
    }
  }

  Future<void> _fetchEmergencies() async {
    try {
      final response = await http.get(Uri.parse('http://localhost:3000/emergencies'));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        _requests = data.map((item) => EmergencyRequest(
          id: item['id'],
          patientName: item['patientName'],
          emergencyType: item['emergencyType'] ?? 'Unknown',
          location: item['location'] ?? 'Unknown Location',
          age: item['age'],
          gender: item['gender'],
          bloodGroup: item['bloodGroup'],
          severity: Severity.values.firstWhere((e) => e.label == item['severity'], orElse: () => Severity.low),
          condition: item['condition'],
          previousReportUrl: item['previousReportUrl'],
          etaMinutes: item['etaMinutes'],
          status: EmergencyStatus.values.firstWhere((e) => e.name == item['status'], orElse: () => EmergencyStatus.pending),
          timestamp: DateTime.parse(item['timestamp']),
          aiPriorityScore: item['aiPriorityScore']?.toDouble() ?? 0.0,
          aiSummary: item['aiSummary'],
        )).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Polling error: $e");
    }
  }

  // Resources
  int _availableICU = 4;
  int _totalICU = 10;
  int _oxygenCylinders = 25;
  int _staffOnDuty = 12;

  int get availableICU => _availableICU;
  int get totalICU => _totalICU;
  int get oxygenCylinders => _oxygenCylinders;
  int get staffOnDuty => _staffOnDuty;

  Future<void> _updateStatus(String id, String status) async {
    try {
      await http.put(
        Uri.parse('http://localhost:3000/emergencies/$id'),
        body: json.encode({'status': status}),
        headers: {'Content-Type': 'application/json'},
      );
      _fetchEmergencies();
    } catch (e) {
      debugPrint("Update error: $e");
    }
  }

  void acceptRequest(String id) => _updateStatus(id, 'accepted');
  void rejectRequest(String id) => _updateStatus(id, 'rejected');
  void admitRequest(String id) => _updateStatus(id, 'admitted');
  void dischargePatient(String id, String outcome) => _updateStatus(id, 'discharged');

  void updateIntake(String id, {String? vitals, double? oxygen, List<String>? reports}) async {
     try {
      await http.put(
        Uri.parse('http://localhost:3000/emergencies/$id'),
        body: json.encode({
          'currentVitals': vitals,
          'requiredOxygen': oxygen,
          'mandatoryReports': reports,
          'status': 'admitted',
        }),
        headers: {'Content-Type': 'application/json'},
      );
      _fetchEmergencies();
    } catch (e) {
      debugPrint("Update error: $e");
    }
  }

  Future<void> syncToGoogleSheets(EmergencyRequest req) async {
    const String scriptUrl = 'https://script.google.com/macros/s/AKfycbz_EXAMPLE_URL/exec';
    try {
      await http.post(
        Uri.parse(scriptUrl),
        body: json.encode({
          'date': DateFormat('MMM dd, EEE').format(req.timestamp),
          'time': DateFormat('hh:mm a').format(req.timestamp),
          'patientName': req.patientName,
          'emergencyType': req.condition,
          'status': req.status.name.toUpperCase(),
        }),
      );
    } catch (e) {
      debugPrint("Google Sheets Sync Error: $e");
    }
  }

  void updateResources({int? icu, int? oxygen, int? staff}) {
    if (icu != null) _availableICU = icu;
    if (oxygen != null) _oxygenCylinders = oxygen;
    if (staff != null) _staffOnDuty = staff;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
