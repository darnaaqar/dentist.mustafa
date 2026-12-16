import 'package:material_ui/material_ui.dart';

import '../../core/app_language.dart';
import '../../core/app_theme.dart';
import '../../data/auth_controller.dart';
import '../../data/clinic_repository.dart';
import '../../domain/clinic_models.dart';
import '../auth/auth_screen.dart';
import 'gallery_section.dart';
import 'privacy_screen.dart';

class ClinicScreen extends StatelessWidget {
  const ClinicScreen({
    super.key,
    required this.auth,
    required this.clinicRepository,
    required this.language,
    required this.onOpenDoctorDashboard,
  });

  final AuthController auth;
  final ClinicRepository clinicRepository;
  final AppLanguage language;
  final VoidCallback onOpenDoctorDashboard;

  bool get isArabic => language.isArabic;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 32),
          children: [
            FutureBuilder<ClinicProfile>(
              future: clinicRepository.getClinicProfile(),
              builder: (context, snapshot) {
                final profile = snapshot.data;
                final imageUrl = profile?.doctorImageUrl?.trim();
                final doctorImage = imageUrl?.isNotEmpty == true
                    ? Image.network(
                        imageUrl!,
                        width: 92,
                        height: 112,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Image.asset(
                          'assets/images/doctor_mustafa.png',
                          width: 92,
                          height: 112,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Image.asset(
                        'assets/images/doctor_mustafa.png',
                        width: 92,
                        height: 112,
                        fit: BoxFit.cover,
                        semanticLabel: language.choose(
                          'صورة الطبيب',
                          'Doctor portrait',
                        ),
                      );
                return Card(
                  color: AppColors.navy,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: doctorImage,
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profile?.name(isArabic) ??
                                    (isArabic
                                        ? 'عيادة د. مصطفى'
                                        : 'Dr Mustafa Dental Clinic'),
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      color: AppColors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                profile?.specialty(isArabic) ??
                                    (isArabic ? 'طب الأسنان' : 'Dental care'),
                                style: const TextStyle(
                                  color: AppColors.turquoise,
                                ),
                              ),
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting)
                                const Padding(
                                  padding: EdgeInsets.only(top: 12),
                                  child: SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.turquoise,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 18),
            _ClinicInfo(repository: clinicRepository, language: language),
            ClinicGallerySection(
              repository: clinicRepository,
              language: language,
            ),
            const SizedBox(height: 6),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PrivacyScreen(
                    language: language,
                    localOnlyMode:
                        auth.demoMode && !clinicRepository.isReadOnly,
                    connectedReadOnly: clinicRepository.isReadOnly,
                  ),
                ),
              ),
              icon: const Icon(Icons.privacy_tip_outlined),
              label: Text(
                language.choose('الخصوصية والبيانات', 'Privacy and data'),
              ),
            ),
            const SizedBox(height: 12),
            AnimatedBuilder(
              animation: auth,
              builder: (context, _) => _AccountCard(
                auth: auth,
                language: language,
                isReadOnly: clinicRepository.isReadOnly,
                onSignIn: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => AuthScreen(auth: auth, language: language),
                  ),
                ),
                onOpenDoctorDashboard: onOpenDoctorDashboard,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              isArabic
                  ? 'لا تشارك معلومات طبية حساسة عبر نموذج حجز الموعد.'
                  : 'Please do not include sensitive medical details in appointment requests.',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.auth,
    required this.language,
    required this.isReadOnly,
    required this.onSignIn,
    required this.onOpenDoctorDashboard,
  });

  final AuthController auth;
  final AppLanguage language;
  final bool isReadOnly;
  final VoidCallback onSignIn;
  final VoidCallback onOpenDoctorDashboard;

  bool get isArabic => language.isArabic;

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser;
    return Card(
      color: AppColors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: user == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isArabic ? 'حسابك' : 'Your account',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isReadOnly
                        ? (isArabic
                              ? 'يمكنك استعراض معلومات العيادة في وضع القراءة فقط.'
                              : 'Clinic information is available in read-only mode.')
                        : (isArabic
                              ? 'سجّل الدخول لإدارة طلبات مواعيدك.'
                              : 'Sign in to manage your appointment requests.'),
                  ),
                  if (!isReadOnly) ...[
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: onSignIn,
                      icon: const Icon(Icons.login),
                      label: Text(isArabic ? 'تسجيل الدخول' : 'Sign in'),
                    ),
                  ],
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    user.isDemo
                        ? user.isAdmin
                              ? language.choose('فريق العيادة', 'Clinic team')
                              : language.choose('حساب مراجع', 'Patient account')
                        : user.displayName ?? user.email,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (!user.isDemo)
                    Text(
                      user.email,
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  if (user.isAdmin) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: onOpenDoctorDashboard,
                      icon: const Icon(Icons.dashboard_outlined),
                      label: Text(
                        isArabic ? 'لوحة العيادة' : 'Clinic dashboard',
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: () => auth.signOut(),
                        child: Text(isArabic ? 'تسجيل الخروج' : 'Sign out'),
                      ),
                      if (!user.isDemo)
                        TextButton(
                          onPressed: () => _confirmDelete(context),
                          child: Text(
                            isArabic ? 'حذف الحساب' : 'Delete account',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final passwordController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isArabic ? 'حذف الحساب' : 'Delete account'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isArabic
                  ? 'سيُحذف حسابك وطلبات مواعيدك. أدخل كلمة المرور للتأكيد.'
                  : 'Your account and appointment requests will be deleted. Enter your password to confirm.',
            ),
            const SizedBox(height: 14),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: isArabic ? 'كلمة المرور' : 'Password',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(isArabic ? 'إلغاء' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(isArabic ? 'حذف نهائي' : 'Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      passwordController.dispose();
      return;
    }
    try {
      await auth.deleteAccount(password: passwordController.text);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isArabic ? 'تم حذف الحساب.' : 'Account deleted.'),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic
                  ? 'تعذّر الحذف. سجّل الدخول مجدداً ثم حاول.'
                  : 'Could not delete the account. Sign in again and retry.',
            ),
          ),
        );
      }
    } finally {
      passwordController.dispose();
    }
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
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
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(value),
      ),
    );
  }
}

class _ClinicInfo extends StatelessWidget {
  const _ClinicInfo({required this.repository, required this.language});

  final ClinicRepository repository;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ClinicProfile>(
      future: repository.getClinicProfile(),
      builder: (context, snapshot) {
        final profile = snapshot.data;
        final bool isArabic = language.isArabic;
        return Column(
          children: [
            _InfoCard(
              icon: Icons.location_on_outlined,
              title: isArabic ? 'العنوان' : 'Location',
              value:
                  profile?.localizedAddress(isArabic)?.trim().isNotEmpty == true
                  ? profile!.localizedAddress(isArabic)!.trim()
                  : (isArabic
                        ? 'سيُضاف عنوان العيادة قريباً.'
                        : 'Clinic address will be added soon.'),
            ),
            _InfoCard(
              icon: Icons.schedule_outlined,
              title: isArabic ? 'ساعات العمل' : 'Opening hours',
              value:
                  profile?.localizedHours(isArabic)?.trim().isNotEmpty == true
                  ? profile!.localizedHours(isArabic)!.trim()
                  : (isArabic
                        ? 'تواصل مع العيادة لمعرفة المواعيد المتاحة.'
                        : 'Contact the clinic for available hours.'),
            ),
          ],
        );
      },
    );
  }
}
