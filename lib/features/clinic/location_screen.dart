import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_language.dart';
import '../../core/app_theme.dart';
import '../../data/clinic_repository.dart';
import '../../domain/clinic_models.dart';

class LocationScreen extends StatelessWidget {
  const LocationScreen({
    super.key,
    required this.clinicRepository,
    required this.language,
  });

  final ClinicRepository clinicRepository;
  final AppLanguage language;

  Future<void> _openMap(BuildContext context, String address) async {
    final uri = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': address,
    });
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && context.mounted) _showError(context);
    } catch (_) {
      if (context.mounted) _showError(context);
    }
  }

  void _showError(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          language.choose('تعذر فتح الخرائط.', 'Could not open maps.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(language.choose('موقع العيادة', 'Clinic location')),
      ),
      body: FutureBuilder<ClinicProfile>(
        future: clinicRepository.getClinicProfile(),
        builder: (context, snapshot) {
          final profile = snapshot.data;
          final address = profile?.localizedAddress(language.isArabic)?.trim();
          final hours = profile?.localizedHours(language.isArabic)?.trim();
          final hasAddress = address?.isNotEmpty == true;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    height: 180,
                    decoration: BoxDecoration(
                      color: AppColors.turquoiseWash,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.location_on_outlined,
                        size: 58,
                        color: AppColors.turquoiseDark,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _LocationInfo(
                    icon: Icons.place_outlined,
                    title: language.choose('العنوان', 'Address'),
                    value: hasAddress
                        ? address!
                        : language.choose(
                            'لم يُضف عنوان العيادة بعد.',
                            'The clinic address has not been added yet.',
                          ),
                  ),
                  _LocationInfo(
                    icon: Icons.schedule_outlined,
                    title: language.choose('ساعات العمل', 'Opening hours'),
                    value: hours?.isNotEmpty == true
                        ? hours!
                        : language.choose(
                            'يرجى التواصل مع العيادة لمعرفة ساعات العمل.',
                            'Contact the clinic for opening hours.',
                          ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: hasAddress
                        ? () => _openMap(context, address!)
                        : null,
                    icon: const Icon(Icons.directions_outlined),
                    label: Text(language.choose('الاتجاهات', 'Get directions')),
                  ),
                  if (snapshot.hasError)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        language.choose(
                          'تعذر تحميل معلومات الموقع.',
                          'Location information could not be loaded.',
                        ),
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LocationInfo extends StatelessWidget {
  const _LocationInfo({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.line),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppColors.turquoiseDark),
        title: Text(title),
        subtitle: Text(value),
        isThreeLine: true,
      ),
    );
  }
}
