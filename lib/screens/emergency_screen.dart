import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/hospital_model.dart';
import '../services/hospital_service.dart';
import '../utils/theme.dart';
 
class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});
 
  @override
  Widget build(BuildContext context) {
    final service = context.watch<HospitalService>();
 
    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: const BoxDecoration(
            color: AppColors.bg2,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Emergency Alert Panel',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'All active emergencies · AI-managed allocation',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.red.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border:
                      Border.all(color: AppColors.red.withOpacity(0.35)),
                ),
                child: Text(
                  '${service.patients.length} ACTIVE',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.red,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        // List
        Expanded(
          child: service.patients.isEmpty
              ? const Center(
                  child: Text(
                    'No active emergencies',
                    style: TextStyle(
                        color: AppColors.textMuted, fontSize: 16),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: service.patients.length,
                  itemBuilder: (ctx, i) =>
                      _EmergencyCard(patient: service.patients[i]),
                ),
        ),
      ],
    );
  }
}
 
class _EmergencyCard extends StatefulWidget {
  final Patient patient;
  const _EmergencyCard({required this.patient});
 
  @override
  State<_EmergencyCard> createState() => _EmergencyCardState();
}
 
class _EmergencyCardState extends State<_EmergencyCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulse;
  bool _showChecklist = false;
  final List<bool> _checks = [false, false, false, false];
 
  static const _prepSteps = [
    'Clear and sanitise assigned bed',
    'Defibrillator / ventilator ready',
    'Blood supply ordered from bank',
    'Specialist doctor on standby',
  ];
 
  Color get _color {
    switch (widget.patient.severity) {
      case Severity.critical: return AppColors.red;
      case Severity.high:     return AppColors.amber;
      case Severity.moderate: return AppColors.blue;
      case Severity.low:      return AppColors.green;
    }
  }
 
  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    if (widget.patient.severity == Severity.critical) {
      _pulse.repeat(reverse: true);
    }
  }
 
  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }
 
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.patient.severity == Severity.critical
                  ? _color.withOpacity(0.35 + 0.35 * _pulse.value)
                  : _color.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _color.withOpacity(0.12),
                      Colors.transparent,
                    ],
                  ),
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16)),
                ),
                child: Row(
                  children: [
                    Icon(
                      widget.patient.severity == Severity.critical
                          ? Icons.warning_rounded
                          : widget.patient.severity == Severity.high
                              ? Icons.priority_high_rounded
                              : Icons.medical_services_rounded,
                      size: 32,
                      color: _color,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                widget.patient.severity.label,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: _color,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                widget.patient.id,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textMuted,
                                  fontFamily: 'monospace',
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.green.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                      color:
                                          AppColors.green.withOpacity(0.3)),
                                ),
                                child: Text(
                                  'AI ${widget.patient.aiConfidence.toStringAsFixed(1)}% confident',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.green,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.patient.condition,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${widget.patient.gender}, ${widget.patient.age} yrs  ·  Blood ${widget.patient.bloodGroup}  ·  ${widget.patient.ambulanceId}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Info chips
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    _Chip(
                        label: 'ICU Bed',
                        value: widget.patient.assignedBed,
                        color: AppColors.blue),
                    const SizedBox(width: 10),
                    _Chip(
                        label: 'Doctor',
                        value: widget.patient.assignedDoctor,
                        color: AppColors.blue),
                    const SizedBox(width: 10),
                    _Chip(
                        label: 'Blood',
                        value: widget.patient.bloodGroup,
                        color: AppColors.red),
                    const SizedBox(width: 10),
                    _Chip(
                        label: 'ETA',
                        value: '${widget.patient.etaMinutes} min',
                        color: AppColors.amber),
                    const SizedBox(width: 10),
                    _Chip(
                        label: 'O2',
                        value: widget.patient.oxygenRequired ? 'Required' : 'Not needed',
                        color: widget.patient.oxygenRequired ? AppColors.red : AppColors.green),
                  ],
                ),
              ),
              // Checklist toggle
              if (_showChecklist)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PREPARATION CHECKLIST',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textMuted,
                          letterSpacing: 1.5,
                          fontFamily: 'monospace',
                        ),
                      ),
                      const SizedBox(height: 8),
                      ..._prepSteps.asMap().entries.map((e) {
                        final i = e.key;
                        final step = e.value;
                        return GestureDetector(
                          onTap: () => setState(() => _checks[i] = !_checks[i]),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: _checks[i]
                                  ? AppColors.green.withOpacity(0.08)
                                  : AppColors.bg3,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: _checks[i]
                                    ? AppColors.green.withOpacity(0.3)
                                    : AppColors.border,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: _checks[i]
                                        ? AppColors.green
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(
                                      color: _checks[i]
                                          ? AppColors.green
                                          : AppColors.textMuted,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: _checks[i]
                                      ? const Icon(Icons.check,
                                          size: 12, color: Colors.black)
                                      : null,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  step,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: _checks[i]
                                        ? AppColors.textMuted
                                        : AppColors.textPrimary,
                                    decoration: _checks[i]
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              // Action buttons
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        context
                            .read<HospitalService>()
                            .prepareForPatient(widget.patient.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                'Ward ready for ${widget.patient.id}'),
                            backgroundColor: AppColors.green,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 12),
                        decoration: BoxDecoration(
                          color: widget.patient.isPrepared
                              ? AppColors.green.withOpacity(0.15)
                              : AppColors.green,
                          borderRadius: BorderRadius.circular(10),
                          border: widget.patient.isPrepared
                              ? Border.all(color: AppColors.green)
                              : null,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.patient.isPrepared) ...[
                              const Icon(Icons.check_circle_rounded, size: 16, color: AppColors.green),
                              const SizedBox(width: 8),
                            ],
                            Text(
                              widget.patient.isPrepared
                                  ? 'Ward Prepared'
                                  : 'Prepare Ward Now',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: widget.patient.isPrepared
                                    ? AppColors.green
                                    : Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () =>
                          setState(() => _showChecklist = !_showChecklist),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border:
                              Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          _showChecklist
                              ? 'Hide Checklist'
                              : 'Show Checklist',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () => context
                          .read<HospitalService>()
                          .admitPatient(widget.patient.id),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: AppColors.red.withOpacity(0.4)),
                        ),
                        child: const Text(
                          'Reroute / Cannot Accept',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.red,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
 
class _Chip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _Chip(
      {required this.label, required this.value, required this.color});
 
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.bg3,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 9,
                color: AppColors.textMuted,
                fontFamily: 'monospace',
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}