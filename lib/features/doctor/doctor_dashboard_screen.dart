import 'package:material_ui/material_ui.dart';

import '../../core/app_language.dart';
import '../../core/app_theme.dart';
import '../../data/auth_controller.dart';
import '../../data/clinic_repository.dart';
import '../../domain/clinic_models.dart';

class DoctorDashboardScreen extends StatelessWidget {
  const DoctorDashboardScreen({
    super.key,
    required this.auth,
    required this.clinicRepository,
    required this.language,
  });

  final AuthController auth;
  final ClinicRepository clinicRepository;
  final AppLanguage language;

  bool get isArabic => language.isArabic;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: auth,
      builder: (context, _) {
        final user = auth.currentUser;
        if (user == null || !user.isAdmin) {
          return Scaffold(
            appBar: AppBar(
              title: Text(isArabic ? 'لوحة العيادة' : 'Clinic dashboard'),
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  isArabic
                      ? 'هذه الصفحة مخصصة لحسابات العيادة المصرّح بها.'
                      : 'This page is only available to authorized clinic accounts.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(isArabic ? 'لوحة العيادة' : 'Clinic dashboard'),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: StreamBuilder<List<ClinicAppointment>>(
                stream: clinicRepository.watchAppointments(user),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return _DashboardMessage(
                      icon: Icons.cloud_off_outlined,
                      text: isArabic
                          ? 'تعذّر تحميل الطلبات. تحقق من صلاحيات حساب العيادة.'
                          : 'Could not load requests. Check clinic account permissions.',
                    );
                  }
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final requests = snapshot.data ?? const [];
                  if (requests.isEmpty) {
                    return _DashboardMessage(
                      icon: Icons.event_available_outlined,
                      text: isArabic
                          ? 'لا توجد طلبات معلّقة.'
                          : 'No pending requests.',
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.all(18),
                    children: [
                      Text(
                        isArabic ? 'طلبات المواعيد' : 'Appointment requests',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isArabic
                            ? 'لا تظهر هنا معلومات طبية؛ تواصل مع المراجع عبر القنوات المعتمدة.'
                            : 'No medical details are shown here. Contact patients through approved channels.',
                        style: const TextStyle(color: AppColors.muted),
                      ),
                      const SizedBox(height: 14),
                      for (final request in requests)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _RequestCard(
                            request: request,
                            language: language,
                            clinicRepository: clinicRepository,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RequestCard extends StatefulWidget {
  const _RequestCard({
    required this.request,
    required this.language,
    required this.clinicRepository,
  });

  final ClinicAppointment request;
  final AppLanguage language;
  final ClinicRepository clinicRepository;

  @override
  State<_RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<_RequestCard> {
  bool _working = false;
  bool _failed = false;

  bool get isArabic => widget.language.isArabic;

  Future<void> _update(AppointmentStatus status) async {
    setState(() {
      _working = true;
      _failed = false;
    });
    try {
      await widget.clinicRepository.updateAppointmentStatus(
        appointmentId: widget.request.id,
        status: status,
      );
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFE4F8FA),
                  child: Icon(Icons.event_note, color: AppColors.navy),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isArabic ? 'طلب موعد' : 'Appointment request',
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${MaterialLocalizations.of(context).formatMediumDate(widget.request.preferredStart)} · ${_formatTime(widget.request.preferredStart)}',
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              widget.request.patientName ??
                  (isArabic
                      ? 'اسم المراجع غير متوفر'
                      : 'Patient name unavailable'),
              style: const TextStyle(
                color: AppColors.navy,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (widget.request.patientEmail case final email?)
              SelectableText(
                email,
                style: const TextStyle(color: AppColors.muted),
              ),
            StreamBuilder<List<ClinicService>>(
              stream: widget.clinicRepository.watchActiveServices(),
              builder: (context, snapshot) {
                final matching = (snapshot.data ?? const <ClinicService>[])
                    .where((service) => service.id == widget.request.serviceId);
                return Text(
                  matching.isNotEmpty
                      ? matching.first.name(isArabic)
                      : (isArabic
                            ? 'الخدمة غير متوفرة'
                            : 'Service unavailable'),
                  style: const TextStyle(color: AppColors.muted),
                );
              },
            ),
            if (_failed) ...[
              const SizedBox(height: 10),
              Text(
                isArabic
                    ? 'تعذّر تحديث الطلب.'
                    : 'Could not update the request.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _working
                        ? null
                        : () => _update(AppointmentStatus.declined),
                    child: Text(isArabic ? 'غير متاح' : 'Decline'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: _working
                        ? null
                        : () => _update(AppointmentStatus.confirmed),
                    child: _working
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(isArabic ? 'تأكيد الموعد' : 'Confirm'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
}

class _DashboardMessage extends StatelessWidget {
  const _DashboardMessage({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: AppColors.turquoiseDark),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
