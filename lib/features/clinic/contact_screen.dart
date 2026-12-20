import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_language.dart';
import '../../core/app_theme.dart';
import '../../data/clinic_repository.dart';
import '../../domain/clinic_models.dart';
import 'location_screen.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({
    super.key,
    required this.clinicRepository,
    required this.language,
  });

  final ClinicRepository clinicRepository;
  final AppLanguage language;

  Future<void> _launch(BuildContext context, Uri uri) async {
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) _showLaunchError(context);
    } catch (_) {
      if (context.mounted) _showLaunchError(context);
    }
  }

  void _showLaunchError(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          language.choose('تعذر فتح التطبيق.', 'Could not open the app.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(language.choose('التواصل', 'Contact'))),
      body: FutureBuilder<ClinicProfile>(
        future: clinicRepository.getClinicProfile(),
        builder: (context, snapshot) {
          final profile = snapshot.data;
          final phone = profile?.phone?.trim();
          final whatsapp = profile?.whatsApp?.trim();
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  Text(
                    language.choose(
                      'تواصل مع العيادة',
                      'Get in touch with the clinic',
                    ),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    language.choose(
                      'للاستفسار عن الخدمات أو المواعيد، استخدم إحدى وسائل التواصل المتاحة.',
                      'Ask about services or appointments using an available contact method.',
                    ),
                  ),
                  const SizedBox(height: 18),
                  _ContactAction(
                    icon: Icons.phone_outlined,
                    title: language.choose('اتصال هاتفي', 'Phone'),
                    value: phone?.isNotEmpty == true
                        ? phone!
                        : language.choose(
                            'رقم الهاتف غير مضاف بعد',
                            'Phone number not added yet',
                          ),
                    enabled: phone?.isNotEmpty == true,
                    onTap: () =>
                        _launch(context, Uri(scheme: 'tel', path: phone)),
                  ),
                  _ContactAction(
                    icon: Icons.chat_outlined,
                    title: 'WhatsApp',
                    value: whatsapp?.isNotEmpty == true
                        ? whatsapp!
                        : language.choose(
                            'رقم واتساب غير مضاف بعد',
                            'WhatsApp number not added yet',
                          ),
                    enabled: whatsapp?.isNotEmpty == true,
                    onTap: () {
                      final digits = whatsapp!.replaceAll(
                        RegExp(r'[^0-9]'),
                        '',
                      );
                      _launch(context, Uri.https('wa.me', '/$digits'));
                    },
                  ),
                  _ContactAction(
                    icon: Icons.location_on_outlined,
                    title: language.choose(
                      'العنوان وساعات العمل',
                      'Address and opening hours',
                    ),
                    value: language.choose(
                      'عرض تفاصيل الموقع',
                      'View location details',
                    ),
                    enabled: true,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => LocationScreen(
                          clinicRepository: clinicRepository,
                          language: language,
                        ),
                      ),
                    ),
                  ),
                  if (snapshot.hasError)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        language.choose(
                          'تعذر تحميل بيانات التواصل.',
                          'Contact details could not be loaded.',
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

class _ContactAction extends StatelessWidget {
  const _ContactAction({
    required this.icon,
    required this.title,
    required this.value,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final bool enabled;
  final VoidCallback onTap;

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
        enabled: enabled,
        leading: Icon(icon, color: AppColors.turquoiseDark),
        title: Text(title),
        subtitle: Text(value),
        trailing: enabled
            ? const Icon(Icons.arrow_forward_ios, size: 16)
            : null,
        onTap: enabled ? onTap : null,
      ),
    );
  }
}
