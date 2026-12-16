import 'package:material_ui/material_ui.dart';

import '../../core/app_language.dart';
import '../../core/app_theme.dart';
import '../../data/auth_controller.dart';
import '../../data/clinic_repository.dart';
import '../../domain/clinic_models.dart';
import '../auth/auth_screen.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({
    super.key,
    required this.auth,
    required this.clinicRepository,
    required this.language,
  });

  final AuthController auth;
  final ClinicRepository clinicRepository;
  final AppLanguage language;

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  bool get isArabic => widget.language.isArabic;

  @override
  Widget build(BuildContext context) {
    if (widget.clinicRepository.isReadOnly) {
      return _ReadOnlyAppointments(language: widget.language);
    }
    final user = widget.auth.currentUser;
    if (user == null) {
      return _SignInPrompt(
        language: widget.language,
        onSignIn: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                AuthScreen(auth: widget.auth, language: widget.language),
          ),
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
          children: [
            Text(
              isArabic ? 'مواعيدي' : 'My appointments',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            _BookingForm(
              clinicRepository: widget.clinicRepository,
              language: widget.language,
              user: user,
            ),
            const SizedBox(height: 24),
            Text(
              isArabic ? 'طلباتك' : 'Your requests',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            StreamBuilder<List<ClinicAppointment>>(
              stream: widget.clinicRepository.watchAppointments(user),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _MessageCard(
                    icon: Icons.cloud_off_outlined,
                    text: isArabic
                        ? 'تعذّر تحميل المواعيد. تحقق من إعداد Firebase وقواعد الوصول.'
                        : 'Could not load appointments. Check Firebase setup and access rules.',
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.all(18),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final appointments = snapshot.data ?? const [];
                if (appointments.isEmpty) {
                  return _MessageCard(
                    icon: Icons.event_available_outlined,
                    text: isArabic
                        ? 'لا توجد طلبات مواعيد بعد.'
                        : 'You have no appointment requests yet.',
                  );
                }
                return Column(
                  children: [
                    for (final appointment in appointments)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _AppointmentCard(
                          appointment: appointment,
                          language: widget.language,
                          services: widget.clinicRepository
                              .watchActiveServices(),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SignInPrompt extends StatelessWidget {
  const _SignInPrompt({required this.language, required this.onSignIn});

  final AppLanguage language;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Card(
            color: AppColors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: const BorderSide(color: AppColors.line),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.calendar_month_outlined,
                    size: 42,
                    color: AppColors.turquoiseDark,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    language.choose(
                      'سجّل الدخول لمتابعة مواعيدك',
                      'Sign in to manage appointments',
                    ),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    language.choose(
                      'يمكنك مشاهدة معلومات العيادة والخدمات بدون حساب.',
                      'You can browse clinic details and services without an account.',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: onSignIn,
                    icon: const Icon(Icons.login),
                    label: Text(
                      language.choose(
                        'تسجيل الدخول أو إنشاء حساب',
                        'Sign in or create account',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReadOnlyAppointments extends StatelessWidget {
  const _ReadOnlyAppointments({required this.language});

  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.event_busy_outlined,
                size: 42,
                color: AppColors.turquoiseDark,
              ),
              const SizedBox(height: 12),
              Text(
                language.choose(
                  'عرض معلومات العيادة فقط',
                  'Clinic information only',
                ),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                language.choose(
                  'طلب المواعيد غير متاح في وضع القراءة فقط.',
                  'Appointment requests are disabled in read-only mode.',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookingForm extends StatefulWidget {
  const _BookingForm({
    required this.clinicRepository,
    required this.language,
    required this.user,
  });

  final ClinicRepository clinicRepository;
  final AppLanguage language;
  final ClinicUser user;

  @override
  State<_BookingForm> createState() => _BookingFormState();
}

class _BookingFormState extends State<_BookingForm> {
  String? _serviceId;
  DateTime? _date;
  int? _hour;
  bool _submitting = false;
  String? _error;
  bool _submitted = false;

  bool get isArabic => widget.language.isArabic;

  // Preferred request times within the clinic's stated 2–10 p.m. hours.
  // These are not a guarantee of availability.
  static const List<int> _hours = [14, 16, 18, 20];

  DateTime? get _preferredStart {
    final date = _date;
    final hour = _hour;
    if (date == null || hour == null) return null;
    return DateTime(date.year, date.month, date.day, hour);
  }

  Future<void> _chooseDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _date ?? now.add(const Duration(days: 1)),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 90)),
      helpText: isArabic ? 'اختر اليوم المناسب' : 'Choose a preferred day',
    );
    if (!mounted || selected == null) return;
    setState(() {
      _date = selected;
      _hour = null;
      _error = null;
    });
  }

  Future<void> _submit() async {
    final preferredStart = _preferredStart;
    if (_serviceId == null || preferredStart == null) {
      setState(
        () => _error = isArabic
            ? 'اختر الخدمة واليوم والوقت أولاً.'
            : 'Choose a service, day, and time first.',
      );
      return;
    }
    if (preferredStart.isBefore(DateTime.now())) {
      setState(
        () => _error = isArabic
            ? 'اختر وقتاً في المستقبل.'
            : 'Choose a future time.',
      );
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
      _submitted = false;
    });
    try {
      await widget.clinicRepository.requestAppointment(
        user: widget.user,
        serviceId: _serviceId!,
        preferredStart: preferredStart,
      );
      if (!mounted) return;
      setState(() => _submitted = true);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _error = isArabic
            ? 'لم يُرسل الطلب. تحقق من الدخول وقواعد Firebase.'
            : 'The request was not sent. Check sign-in and Firebase rules.',
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isArabic ? 'طلب موعد جديد' : 'Request an appointment',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            StreamBuilder<List<ClinicService>>(
              stream: widget.clinicRepository.watchActiveServices(),
              builder: (context, snapshot) {
                final services = snapshot.data ?? const <ClinicService>[];
                return DropdownButtonFormField<String>(
                  initialValue:
                      services.any((service) => service.id == _serviceId)
                      ? _serviceId
                      : null,
                  decoration: InputDecoration(
                    labelText: isArabic ? 'الخدمة' : 'Service',
                    prefixIcon: const Icon(Icons.medical_services_outlined),
                  ),
                  items: [
                    for (final service in services)
                      DropdownMenuItem(
                        value: service.id,
                        child: Text(service.name(isArabic)),
                      ),
                  ],
                  onChanged: services.isEmpty
                      ? null
                      : (value) => setState(() {
                          _serviceId = value;
                          _error = null;
                        }),
                );
              },
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _chooseDate,
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text(
                _date == null
                    ? (isArabic ? 'اختر اليوم' : 'Choose a day')
                    : MaterialLocalizations.of(
                        context,
                      ).formatMediumDate(_date!),
              ),
            ),
            if (_date != null) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final hour in _hours)
                    ChoiceChip(
                      label: Text(_formatHour(hour)),
                      selected: _hour == hour,
                      onSelected: (_) => setState(() {
                        _hour = hour;
                        _error = null;
                      }),
                    ),
                ],
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (_submitted) ...[
              const SizedBox(height: 12),
              Text(
                isArabic
                    ? 'تم إرسال طلبك؛ ستؤكد العيادة الموعد.'
                    : 'Request sent; the clinic will confirm the appointment.',
                style: const TextStyle(color: AppColors.turquoiseDark),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _submitting ? null : _submit,
                icon: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(isArabic ? 'إرسال طلب الموعد' : 'Send request'),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isArabic
                  ? 'هذا طلب مبدئي وليس تأكيداً نهائياً للموعد.'
                  : 'This is a request, not a confirmed appointment.',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }

  String _formatHour(int hour) {
    final hourText = hour.toString().padLeft(2, '0');
    return '$hourText:00';
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({
    required this.appointment,
    required this.language,
    required this.services,
  });

  final ClinicAppointment appointment;
  final AppLanguage language;
  final Stream<List<ClinicService>> services;

  @override
  Widget build(BuildContext context) {
    final bool isArabic = language.isArabic;
    return StreamBuilder<List<ClinicService>>(
      stream: services,
      builder: (context, snapshot) {
        final List<ClinicService> list = snapshot.data ?? const [];
        final matchingServices = list.where(
          (service) => service.id == appointment.serviceId,
        );
        final String serviceName = matchingServices.isEmpty
            ? (isArabic ? 'خدمة العيادة' : 'Clinic service')
            : matchingServices.first.name(isArabic);
        return Card(
          color: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.line),
          ),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFE4F8FA),
              child: Icon(Icons.event_note, color: AppColors.navy),
            ),
            title: Text(serviceName),
            subtitle: Text(
              '${MaterialLocalizations.of(context).formatMediumDate(appointment.preferredStart)} · ${_formatTime(appointment.preferredStart)}',
            ),
            trailing: _StatusChip(
              status: appointment.status,
              language: language,
            ),
          ),
        );
      },
    );
  }

  String _formatTime(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status, required this.language});

  final AppointmentStatus status;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final (String label, Color color) = switch (status) {
      AppointmentStatus.pending => (
        language.choose('بانتظار التأكيد', 'Pending'),
        const Color(0xFF8A5A00),
      ),
      AppointmentStatus.confirmed => (
        language.choose('مؤكد', 'Confirmed'),
        const Color(0xFF157A4A),
      ),
      AppointmentStatus.declined => (
        language.choose('غير متاح', 'Unavailable'),
        const Color(0xFFB3261E),
      ),
      AppointmentStatus.cancelled => (
        language.choose('ملغي', 'Cancelled'),
        AppColors.muted,
      ),
      AppointmentStatus.completed => (
        language.choose('مكتمل', 'Completed'),
        AppColors.navy,
      ),
    };
    return Chip(
      label: Text(label),
      labelStyle: TextStyle(color: color, fontSize: 11),
      backgroundColor: color.withValues(alpha: 0.08),
      side: BorderSide.none,
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.white,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(icon, color: AppColors.turquoiseDark),
            const SizedBox(width: 12),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }
}
