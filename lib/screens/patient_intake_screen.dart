import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:animate_do/animate_do.dart';
import 'package:printing/printing.dart';
import '../services/hospital_service.dart';
import '../models/emergency_model.dart';
import '../utils/theme.dart';
import 'smart_report_view.dart';

class PatientIntakeScreen extends StatefulWidget {
  final EmergencyRequest? selectedRequest;
  const PatientIntakeScreen({super.key, this.selectedRequest});

  @override
  State<PatientIntakeScreen> createState() => _PatientIntakeScreenState();
}

class _PatientIntakeScreenState extends State<PatientIntakeScreen> {
  final _vitalsController = TextEditingController();
  final _oxygenController = TextEditingController();
  final List<String> _mandatoryReports = ['Blood Panel', 'X-Ray', 'ECG'];
  final List<String> _selectedReports = [];

  @override
  Widget build(BuildContext context) {
    final service = context.watch<HospitalService>();
    final requests = service.requests.where((r) => r.status == EmergencyStatus.accepted).toList();
    
    final currentReq = widget.selectedRequest ?? (requests.isNotEmpty ? requests.first : null);

    if (currentReq == null) {
      return Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('PATIENT RECORDS GALLERY', 
                style: TextStyle(letterSpacing: 2, color: AppColors.textSecondary)),
              Text('Global Synced Reports', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28)),
              const SizedBox(height: 32),
              Expanded(
                child: service.reports.isEmpty 
                  ? const Center(child: Text('No synced reports available yet.'))
                  : GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: service.reports.length,
                      itemBuilder: (context, index) {
                        final report = service.reports[index];
                        return Card(
                          color: AppColors.bg2,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(FontAwesomeIcons.filePdf, color: AppColors.red, size: 32),
                                const SizedBox(height: 16),
                                Text(report['patientName'], 
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                                const SizedBox(height: 4),
                                Text(report['reportName'], style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                Text(report['date'], style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                                const Spacer(),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: () async {
                                      final bytes = base64Decode(report['fileContent']);
                                      await Printing.layoutPdf(onLayout: (format) async => bytes);
                                    },
                                    icon: const Icon(Icons.open_in_new, size: 14),
                                    label: const Text('OPEN REPORT', style: TextStyle(fontSize: 11)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(currentReq),
            const SizedBox(height: 24),
            Expanded(
              child: Row(
                children: [
                  // Left Side: Previous Medical Report (Mock PDF View)
                  Expanded(flex: 1, child: _buildPreviousReport(currentReq)),
                  const SizedBox(width: 24),
                  // Right Side: Current Intake Form
                  Expanded(flex: 1, child: _buildIntakeForm(context, currentReq)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(EmergencyRequest req) {
    return Row(
      children: [
        IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back)),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('PATIENT INTAKE', style: TextStyle(letterSpacing: 2, color: AppColors.textSecondary)),
            Text(req.patientName, style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28)),
          ],
        ),
        const Spacer(),
        _buildSeverityBadge(req.severity),
      ],
    );
  }

  Widget _buildSeverityBadge(Severity severity) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: severity.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: severity.color.withOpacity(0.3)),
      ),
      child: Text(severity.label, style: TextStyle(color: severity.color, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildPreviousReport(EmergencyRequest req) {
    final service = context.watch<HospitalService>();
    final patientReports = service.reports.where((r) => r['patientName'] == req.patientName).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('PATIENT MEDICAL REPORTS (SYNCED)', 
          style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
        const SizedBox(height: 16),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.bg2,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: patientReports.isEmpty 
              ? const Center(child: Text('No synced reports for this patient.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: patientReports.length,
                  itemBuilder: (context, index) {
                    final report = patientReports[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      color: AppColors.bg3,
                      child: ListTile(
                        leading: const Icon(FontAwesomeIcons.filePdf, color: AppColors.red),
                        title: Text(report['reportName'], style: const TextStyle(fontSize: 14)),
                        subtitle: Text(report['date'], style: const TextStyle(fontSize: 12)),
                        trailing: IconButton(
                          icon: const Icon(Icons.open_in_new, size: 20),
                          onPressed: () async {
                            final bytes = base64Decode(report['fileContent']);
                            await Printing.layoutPdf(onLayout: (format) async => bytes);
                          },
                        ),
                      ),
                    );
                  },
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildIntakeForm(BuildContext context, EmergencyRequest req) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('CURRENT EMERGENCY STATUS', 
          style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
        const SizedBox(height: 16),
        Expanded(
          child: Card(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTextField('Current Vitals (BP, Temp, Sugar)', _vitalsController, maxLines: 3),
                  const SizedBox(height: 24),
                  _buildTextField('Oxygen Required (Liters/min)', _oxygenController, keyboardType: TextInputType.number),
                  const SizedBox(height: 24),
                  const Text('Mandatory Reports Needed', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: _mandatoryReports.map((report) {
                      final isSelected = _selectedReports.contains(report);
                      return FilterChip(
                        label: Text(report),
                        selected: isSelected,
                        onSelected: (val) {
                          setState(() {
                            val ? _selectedReports.add(report) : _selectedReports.remove(report);
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 32),
                  _buildSmartSummary(req),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () {
                        context.read<HospitalService>().updateIntake(
                          req.id,
                          vitals: _vitalsController.text,
                          oxygen: double.tryParse(_oxygenController.text),
                          reports: _selectedReports,
                        );
                        
                        // Navigate to the official document view
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SmartReportView(request: req.copyWith(
                              currentVitals: _vitalsController.text,
                              requiredOxygen: double.tryParse(_oxygenController.text),
                              mandatoryReports: _selectedReports,
                            )),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('FINALIZE & GENERATE SMART REPORT', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {int maxLines = 1, TextInputType? keyboardType}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.bg.withOpacity(0.5),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }

  Widget _buildSmartSummary(EmergencyRequest req) {
    return FadeIn(
      child: Container(
        padding: const EdgeInsets.all(16),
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
                Icon(Icons.auto_awesome, size: 16, color: AppColors.primary),
                SizedBox(width: 8),
                Text('AI REPORT PREVIEW (PREVIOUS + CURRENT)', 
                  style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Combining patient history of hypertension with current vitals (${_vitalsController.text.isEmpty ? "Pending" : _vitalsController.text}). '
              'The system recommends immediate preparation of ICU-B01 with specialized cardiac monitoring.',
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }
}
