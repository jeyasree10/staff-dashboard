import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:printing/printing.dart';
import '../services/hospital_service.dart';
import '../models/emergency_model.dart';
import '../utils/theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 32),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: _buildEmergencyFeed(context)),
                  const SizedBox(width: 24),
                  Expanded(flex: 1, child: _buildResourceSummary(context)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('EMERGENCY CONTROL PANEL', 
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                letterSpacing: 2, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Text('Live Response Ticker', 
              style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 32)),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.red.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              FadeIn(
                child: const Icon(Icons.circle, color: AppColors.red, size: 12)),
              const SizedBox(width: 8),
              const Text('SYSTEM LIVE', style: TextStyle(color: AppColors.red, fontWeight: FontWeight.bold)),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildEmergencyFeed(BuildContext context) {
    final service = context.watch<HospitalService>();
    final requests = service.requests;

    if (requests.isEmpty) {
      return Center(
        child: Text('No active emergencies.', style: TextStyle(color: AppColors.textMuted)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('ACTIVE REQUESTS (${requests.length})', 
          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final req = requests[index];
              return FadeInUp(
                delay: Duration(milliseconds: index * 100),
                child: _buildEmergencyCard(context, req),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmergencyCard(BuildContext context, EmergencyRequest req) {
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPriorityIndicator(req),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(req.patientName, 
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                          const SizedBox(width: 12),
                          _buildStatusChip(req.status),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.emergency, size: 16, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Text(req.emergencyType.toUpperCase(), 
                            style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, letterSpacing: 1.2)),
                        ],
                      ),
                    ],
                  ),
                ),
                _buildAIInsight(req),
              ],
            ),
            const Divider(height: 32, color: AppColors.border),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('DESCRIPTION', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      Text(req.condition, style: const TextStyle(fontSize: 14, color: Colors.white70)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('LOCATION', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      Text(req.location, style: const TextStyle(fontSize: 14, color: Colors.white70)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  _buildInfoItem(Icons.timer_outlined, 'ETA: ${req.etaMinutes}m'),
                  const SizedBox(width: 16),
                  _buildInfoItem(Icons.bloodtype_outlined, req.bloodGroup),
                  const SizedBox(width: 16),
                  _buildInfoItem(Icons.person_outline, '${req.age}y • ${req.gender}'),
                  const SizedBox(width: 32),
                  _buildActionButtons(context, req),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityIndicator(EmergencyRequest req) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: req.severity.color.withOpacity(0.1),
        shape: BoxShape.circle,
        border: Border.all(color: req.severity.color.withOpacity(0.3), width: 2),
      ),
      child: Center(
        child: Text(req.severity.label[0], 
          style: TextStyle(color: req.severity.color, fontWeight: FontWeight.w900, fontSize: 24)),
      ),
    );
  }

  Widget _buildStatusChip(EmergencyStatus status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.bg3,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(status.name.toUpperCase(), 
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textMuted)),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildAIInsight(EmergencyRequest req) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, size: 12, color: AppColors.primary),
              SizedBox(width: 4),
              Text('AI INSIGHT', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 4),
          Text(req.aiSummary ?? 'Analyzing history...', 
            maxLines: 2, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, EmergencyRequest req) {
    final service = context.read<HospitalService>();
    
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Accept Button
        ElevatedButton(
          onPressed: req.status == EmergencyStatus.pending ? () => service.acceptRequest(req.id) : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: const Text('ACCEPT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        ),
        const SizedBox(width: 8),
        
        // Reject Button
        OutlinedButton(
          onPressed: req.status == EmergencyStatus.pending ? () => service.rejectRequest(req.id) : null,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.red),
            foregroundColor: AppColors.red,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: const Text('REJECT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        ),
        const SizedBox(width: 8),

        // Admit Button
        ElevatedButton(
          onPressed: req.status == EmergencyStatus.accepted ? () => service.admitRequest(req.id) : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.green,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: const Text('ADMIT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        ),
        const SizedBox(width: 8),

        // Discharge Button
        ElevatedButton(
          onPressed: req.status == EmergencyStatus.admitted ? () => service.dischargePatient(req.id, "Recovered") : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.amber,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: const Text('DISCHARGE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      ],
    );
  }

  Widget _buildResourceSummary(BuildContext context) {
    final service = context.watch<HospitalService>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('HOSPITAL CAPACITY', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
        const SizedBox(height: 16),
        _buildResourceCard('ICU BEDS', '${service.availableICU}/${service.totalICU}', 
          service.availableICU / service.totalICU, AppColors.blue),
        const SizedBox(height: 16),
        _buildResourceCard('O2 LEVEL', '${service.oxygenCylinders} units', 0.8, AppColors.green),
        const SizedBox(height: 16),
        _buildResourceCard('ON DUTY', '${service.staffOnDuty} staff', 0.6, AppColors.amber),
      ],
    );
  }


  Widget _buildResourceCard(String title, String value, double progress, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: color.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              borderRadius: BorderRadius.circular(4),
              minHeight: 6,
            ),
          ],
        ),
      ),
    );
  }
}
