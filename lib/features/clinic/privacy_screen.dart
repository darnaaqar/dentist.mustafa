import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_language.dart';
import '../../core/app_theme.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({
    super.key,
    required this.language,
    required this.localOnlyMode,
    this.connectedReadOnly = false,
  });

  final AppLanguage language;
  final bool localOnlyMode;
  final bool connectedReadOnly;

  Future<void> _openPage(BuildContext context, String url) async {
    final bool opened;
    try {
      opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            language.choose('تعذر فتح الرابط', 'Could not open the link'),
          ),
        ),
      );
      return;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            language.choose('تعذر فتح الرابط', 'Could not open the link'),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(language.choose('الخصوصية والبيانات', 'Privacy and data')),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.privacy_tip_outlined,
                      color: AppColors.turquoise,
                      size: 30,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        language.choose(
                          'بياناتك تُستخدم لإدارة الحساب وطلبات المواعيد.',
                          'Your data is used to manage your account and appointment requests.',
                        ),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _PrivacySection(
                icon: Icons.inventory_2_outlined,
                title: language.choose(
                  'البيانات المستخدمة',
                  'Information used',
                ),
                body: language.choose(
                  localOnlyMode
                      ? 'في هذا الإصدار، تبقى طلبات المواعيد في ذاكرة التطبيق على جهازك ولا تُرسل إلى قاعدة بيانات العيادة.'
                      : connectedReadOnly
                      ? 'يقرأ هذا الإصدار معلومات العيادة والخدمات العامة من Firebase فقط، ولا ينشئ حسابات أو طلبات مواعيد.'
                      : 'يستخدم التطبيق بريدك الإلكتروني واسم العرض وبيانات طلب الموعد مثل الخدمة والوقت المفضّل وحالة الطلب. لا يطلب رقم الهاتف أو الموقع أو الصور الطبية.',
                  localOnlyMode
                      ? 'In this build, appointment requests stay in the app memory on your device and are not sent to the clinic database.'
                      : connectedReadOnly
                      ? 'This build reads public clinic and service information from Firebase only. It does not create accounts or appointment requests.'
                      : 'The app uses your email, display name, and appointment-request details such as service, preferred time, and request status. It does not ask for your phone number, location, or medical images.',
                ),
              ),
              _PrivacySection(
                icon: Icons.tune_outlined,
                title: language.choose('سبب الاستخدام', 'Why it is used'),
                body: language.choose(
                  localOnlyMode
                      ? 'تُستخدم البيانات لعرض مسار طلب الموعد أثناء استخدام التطبيق.'
                      : connectedReadOnly
                      ? 'تُستخدم المعلومات العامة لاستعراض خدمات العيادة ومعلوماتها.'
                      : 'تُستخدم هذه البيانات لتسجيل الدخول، إرسال طلب الموعد، وعرض طلباتك للعيادة.',
                  localOnlyMode
                      ? 'The sample information only previews the appointment-request flow in the app.'
                      : connectedReadOnly
                      ? 'Public information is used only to browse clinic details and services.'
                      : 'This information is used to sign in, submit appointment requests, and show your requests to the clinic.',
                ),
              ),
              _PrivacySection(
                icon: Icons.cloud_outlined,
                title: language.choose(
                  'التخزين والخدمات',
                  'Storage and services',
                ),
                body: language.choose(
                  localOnlyMode
                      ? 'تبقى البيانات في ذاكرة التطبيق وتُمسح عند إغلاقه.'
                      : connectedReadOnly
                      ? 'تُقرأ معلومات العيادة والخدمات من Cloud Firestore. لا يتضمن التطبيق أدوات إعلانات أو تحليلات.'
                      : 'تُعالج بيانات الحساب والمواعيد بواسطة Firebase Authentication وCloud Firestore. لا يتضمن التطبيق أدوات إعلانات أو تحليلات.',
                  localOnlyMode
                      ? 'Information stays in app memory and is cleared when the app closes.'
                      : connectedReadOnly
                      ? 'Clinic and service details are read from Cloud Firestore. The app does not include advertising or analytics tools.'
                      : 'Account and appointment data are processed by Firebase Authentication and Cloud Firestore. The app does not include advertising or analytics tools.',
                ),
              ),
              _PrivacySection(
                icon: Icons.delete_outline,
                title: language.choose('حذف الحساب', 'Delete your account'),
                body: language.choose(
                  localOnlyMode
                      ? 'لا يُنشأ حساب عبر الإنترنت في هذا الإصدار. تُمسح طلبات المعاينة من الذاكرة عند إغلاق التطبيق.'
                      : connectedReadOnly
                      ? 'لا ينشئ هذا الإصدار حسابات عبر الإنترنت، لذلك لا يخزن بيانات حساب شخصية.'
                      : 'يمكنك حذف الحساب من صفحة العيادة والحساب. يحذف التطبيق ملف الحساب وطلبات المواعيد المرتبطة به ثم يحذف حساب تسجيل الدخول.',
                  localOnlyMode
                      ? 'This build does not create an online account. Appointment previews in memory are cleared when the app closes.'
                      : connectedReadOnly
                      ? 'This build does not create online accounts, so it does not store personal account information.'
                      : 'You can delete your account from the Clinic and Account page. The app deletes the account profile and its appointment requests, then deletes the sign-in account.',
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => _openPage(
                  context,
                  'https://mustafa-alrifaie.bonto.page/privacy.html',
                ),
                icon: const Icon(Icons.open_in_new),
                label: Text(
                  language.choose('سياسة الخصوصية', 'Privacy policy'),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => _openPage(
                  context,
                  'https://mustafa-alrifaie.bonto.page/delete-account.html',
                ),
                icon: const Icon(Icons.open_in_new),
                label: Text(
                  language.choose('طلب حذف الحساب', 'Request account deletion'),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.turquoiseWash,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  language.choose(
                    'لا تُدخل أعراضاً أو تشخيصاً أو معلومات طبية حساسة في طلب الموعد.',
                    'Do not enter symptoms, diagnoses, or sensitive medical information in an appointment request.',
                  ),
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppColors.navy),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrivacySection extends StatelessWidget {
  const _PrivacySection({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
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
              Icon(icon, color: AppColors.turquoiseDark),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      body,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.muted,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
