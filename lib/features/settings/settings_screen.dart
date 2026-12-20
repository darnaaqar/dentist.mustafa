import 'package:material_ui/material_ui.dart';

import '../../core/app_language.dart';
import '../../core/app_theme.dart';
import '../../data/auth_controller.dart';
import '../../data/clinic_repository.dart';
import '../clinic/clinic_screen.dart';
import '../clinic/privacy_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.auth,
    required this.clinicRepository,
    required this.language,
    required this.onLanguageChanged,
    required this.onOpenDoctorDashboard,
  });

  final AuthController auth;
  final ClinicRepository clinicRepository;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final VoidCallback onOpenDoctorDashboard;

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Text(
              language.choose('الإعدادات', 'Settings'),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            Card(
              color: AppColors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: AppColors.line),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.account_circle_outlined),
                    title: Text(
                      language.choose('الحساب والعيادة', 'Account and clinic'),
                    ),
                    subtitle: Text(
                      user == null
                          ? language.choose(
                              'إدارة الحساب ومعلومات العيادة',
                              'Manage your account and clinic details',
                            )
                          : (user.displayName?.trim().isNotEmpty == true
                                ? user.displayName!.trim()
                                : user.email),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ClinicScreen(
                          auth: auth,
                          clinicRepository: clinicRepository,
                          language: language,
                          onOpenDoctorDashboard: onOpenDoctorDashboard,
                        ),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.language_outlined),
                    title: Text(language.choose('لغة التطبيق', 'App language')),
                    subtitle: Text(language.choose('العربية', 'English')),
                    trailing: const Icon(Icons.swap_horiz),
                    onTap: () => onLanguageChanged(
                      language.isArabic
                          ? AppLanguage.english
                          : AppLanguage.arabic,
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.notifications_none),
                    title: Text(language.choose('الإشعارات', 'Notifications')),
                    subtitle: Text(
                      language.choose(
                        'الإشعارات غير مفعّلة في هذا الإصدار.',
                        'Notifications are not enabled in this version.',
                      ),
                    ),
                    enabled: false,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Card(
              color: AppColors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: AppColors.line),
              ),
              child: ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: Text(
                  language.choose('الخصوصية والبيانات', 'Privacy and data'),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PrivacyScreen(
                      language: language,
                      localOnlyMode:
                          auth.demoMode && !clinicRepository.isReadOnly,
                      connectedReadOnly: clinicRepository.isReadOnly,
                    ),
                  ),
                ),
              ),
            ),
            if (user != null) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: auth.signOut,
                icon: const Icon(Icons.logout),
                label: Text(language.choose('تسجيل الخروج', 'Sign out')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
