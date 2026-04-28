import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:animate_do/animate_do.dart';
import '../services/hospital_service.dart';
import '../models/emergency_model.dart';
import '../models/patient_history_model.dart';
import '../utils/theme.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<HospitalService>();
    final history = service.allEmergencies;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 32),
            _buildAuditStats(history),
            const SizedBox(height: 24),
            Expanded(
              child: Card(
                child: history.isEmpty 
                  ? const Center(child: Text('No historical records found.'))
                  : _buildHistoryTable(history),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final service = context.read<HospitalService>();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('PATIENT AUDIT LOG', 
              style: Theme.of(context).textTheme.titleLarge?.copyWith(letterSpacing: 2, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Text('Full Audit Log & Outcomes', 
              style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 32)),
          ],
        ),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: () async {
                for (var req in service.allEmergencies) {
                  await service.syncToGoogleSheets(req);
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Syncing data to Google Sheets...'))
                );
              },
              icon: const Icon(Icons.cloud_upload),
              label: const Text('SYNC TO GOOGLE SHEETS'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.download),
              label: const Text('EXPORT TO CSV'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.bg3,
                side: const BorderSide(color: AppColors.border),
              ),
            ),
          ],
        )
      ],
    );
  }

  Widget _buildAuditStats(List<EmergencyRequest> history) {
    final total = history.length;
    final admitted = history.where((e) => e.status == EmergencyStatus.admitted).length;
    final discharged = history.where((e) => e.status == EmergencyStatus.discharged).length;

    return Row(
      children: [
        _statBox('TOTAL APPOINTMENTS', total.toString(), AppColors.blue),
        const SizedBox(width: 16),
        _statBox('CURRENTLY ADMITTED', admitted.toString(), AppColors.amber),
        const SizedBox(width: 16),
        _statBox('TOTAL DISCHARGED', discharged.toString(), AppColors.green),
      ],
    );
  }

  Widget _statBox(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildHistoryTable(List<EmergencyRequest> history) {
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 40,
          columns: const [
            DataColumn(label: Text('DATE / DAY')),
            DataColumn(label: Text('TIME')),
            DataColumn(label: Text('PATIENT NAME')),
            DataColumn(label: Text('EMERGENCY TYPE')),
            DataColumn(label: Text('STATUS')),
          ],
          rows: history.map((req) {
            return DataRow(
              cells: [
                DataCell(Text(DateFormat('MMM dd, EEE').format(req.timestamp))),
                DataCell(Text(DateFormat('hh:mm a').format(req.timestamp))),
                DataCell(Text(req.patientName, style: const TextStyle(fontWeight: FontWeight.bold))),
                DataCell(Text(req.condition)),
                DataCell(_buildStatusBadge(req.status)),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(EmergencyStatus status) {
    Color color;
    switch (status) {
      case EmergencyStatus.pending:    color = AppColors.amber; break;
      case EmergencyStatus.accepted:   color = AppColors.blue; break;
      case EmergencyStatus.admitted:   color = AppColors.red; break;
      case EmergencyStatus.discharged: color = AppColors.green; break;
      case EmergencyStatus.rejected:   color = Colors.grey; break;
      default:                         color = AppColors.textMuted;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(status.name.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}
