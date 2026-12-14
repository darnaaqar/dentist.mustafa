import 'package:material_ui/material_ui.dart';

import '../../core/app_language.dart';
import '../../core/app_theme.dart';
import '../../data/clinic_repository.dart';
import '../../domain/clinic_models.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({
    super.key,
    required this.clinicRepository,
    required this.language,
    required this.onBookAppointment,
  });

  final ClinicRepository clinicRepository;
  final AppLanguage language;
  final VoidCallback onBookAppointment;

  @override
  Widget build(BuildContext context) {
    final bool isArabic = language.isArabic;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: StreamBuilder<List<ClinicService>>(
          stream: clinicRepository.watchActiveServices(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _StateMessage(
                icon: Icons.cloud_off_outlined,
                title: isArabic
                    ? 'تعذّر تحميل الخدمات'
                    : 'Services unavailable',
                body: isArabic
                    ? 'تحقق من اتصال الإنترنت وحاول مرة أخرى.'
                    : 'Check your connection and try again.',
              );
            }
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final services = snapshot.data ?? const [];
            if (services.isEmpty) {
              return _StateMessage(
                icon: Icons.medical_services_outlined,
                title: isArabic
                    ? 'الخدمات قيد الإعداد'
                    : 'Services are being set up',
                body: isArabic
                    ? 'ستظهر الخدمات هنا بعد أن تضيفها العيادة.'
                    : 'The clinic will add its services here.',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
              itemCount: services.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      language.choose('خدمات العيادة', 'Clinic services'),
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  );
                }
                final service = services[index - 1];
                return _ServiceTile(
                  service: service,
                  language: language,
                  onBook: onBookAppointment,
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({
    required this.service,
    required this.language,
    required this.onBook,
  });

  final ClinicService service;
  final AppLanguage language;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final bool isArabic = language.isArabic;
    return Card(
      color: AppColors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.turquoise.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.medical_services_outlined,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.name(isArabic),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    service.description(isArabic),
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: onBook,
                    icon: const Icon(Icons.calendar_month_outlined, size: 18),
                    label: Text(
                      language.choose('اطلب موعداً', 'Request a time'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StateMessage extends StatelessWidget {
  const _StateMessage({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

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
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(body, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
