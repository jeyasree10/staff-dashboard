import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/emergency_model.dart';
import '../utils/theme.dart';

class SmartReportView extends StatelessWidget {
  final EmergencyRequest request;

  const SmartReportView({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('OFFICIAL MEDICAL REPORT'),
        backgroundColor: AppColors.bg2,
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.print)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.share)),
        ],
      ),
      body: Center(
        child: Container(
          width: 800,
          margin: const EdgeInsets.symmetric(vertical: 40),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20),
            ],
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(60),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHospitalHeader(),
                const Divider(thickness: 2, height: 40),
                _buildPatientSection(),
                const SizedBox(height: 32),
                _buildHistorySection(),
                const SizedBox(height: 32),
                _buildCurrentEmergencySection(),
                const SizedBox(height: 40),
                _buildAISummary(),
                const SizedBox(height: 60),
                _buildSignatureSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHospitalHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('HOSPITAL EMERGENCY RESPONSE', 
              style: TextStyle(color: Colors.black, fontSize: 24, fontWeight: FontWeight.bold)),
            const Text('Alpha Medical Center - Emergency Dept.', style: TextStyle(color: Colors.grey)),
            Text('Report ID: ${request.id}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
        const Icon(FontAwesomeIcons.hospitalUser, color: Colors.indigo, size: 48),
      ],
    );
  }

  Widget _buildPatientSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildInfoBlock('PATIENT NAME', request.patientName),
        _buildInfoBlock('AGE / GENDER', '${request.age} / ${request.gender}'),
        _buildInfoBlock('BLOOD GROUP', request.bloodGroup),
        _buildInfoBlock('DATE', 'April 27, 2026'),
      ],
    );
  }

  Widget _buildInfoBlock(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
        Text(value, style: const TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildHistorySection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('PREVIOUS MEDICAL HISTORY (AUTO-FETCHED)', 
            style: TextStyle(color: Colors.indigo, fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text(
            'Patient has a documented history of hypertension and chronic kidney disease (CKD). '
            'Registration records show allergy to Penicillin. Last recorded BP: 145/95 mmHg.',
            style: TextStyle(color: Colors.black87, fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 12),
          const Text('LINKED DOCUMENT: reg_medical_history_v2.pdf', 
            style: TextStyle(color: Colors.blue, fontSize: 11, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }

  Widget _buildCurrentEmergencySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('CURRENT EMERGENCY ASSESSMENT', 
          style: TextStyle(color: Colors.indigo, fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        _buildDetailRow('Emergency Type:', request.condition),
        _buildDetailRow('Severity Level:', request.severity.label),
        _buildDetailRow('Current Vitals:', request.currentVitals ?? 'N/A'),
        _buildDetailRow('O2 Required:', '${request.requiredOxygen ?? 0} L/min'),
        _buildDetailRow('Mandatory Reports:', request.mandatoryReports?.join(', ') ?? 'None'),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          SizedBox(width: 150, child: Text(label, style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600))),
          Expanded(child: Text(value, style: const TextStyle(color: Colors.black))),
        ],
      ),
    );
  }

  Widget _buildAISummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.indigo.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, color: Colors.indigo, size: 16),
              SizedBox(width: 8),
              Text('AI SMART SUMMARY', style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            request.aiSummary ?? 'AI analyzing correlation between history and current trauma...',
            style: const TextStyle(color: Colors.black87, fontSize: 13, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _buildSignatureSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildSignature('Admitting Officer'),
        _buildSignature('Emergency Specialist'),
      ],
    );
  }

  Widget _buildSignature(String role) {
    return Column(
      children: [
        Container(width: 150, height: 1, color: Colors.black),
        const SizedBox(height: 4),
        Text(role, style: const TextStyle(color: Colors.grey, fontSize: 10)),
      ],
    );
  }
}
