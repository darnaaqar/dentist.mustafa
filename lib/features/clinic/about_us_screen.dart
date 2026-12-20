import 'package:material_ui/material_ui.dart';

import '../../core/app_language.dart';
import '../../core/app_theme.dart';
import '../../data/clinic_repository.dart';
import '../../domain/clinic_models.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({
    super.key,
    required this.clinicRepository,
    required this.language,
  });

  final ClinicRepository clinicRepository;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(language.choose('عن العيادة', 'About us'))),
      body: FutureBuilder<ClinicProfile>(
        future: clinicRepository.getClinicProfile(),
        builder: (context, snapshot) {
          final profile =
              snapshot.data ??
              const ClinicProfile(
                nameAr: 'عيادة د. مصطفى',
                nameEn: 'Dr Mustafa Dental Clinic',
                specialtyAr: 'طب الأسنان',
                specialtyEn: 'Dental care',
                taglineAr: '',
                taglineEn: '',
              );
          final about = profile.doctorAbout(language.isArabic);
          final qualifications = language.isArabic
              ? profile.doctorQualificationsAr
              : profile.doctorQualificationsEn;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE5F5FF), Color(0xFFBCE5FF)],
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.name(language.isArabic),
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          profile.specialty(language.isArabic),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: AppColors.turquoiseDark),
                        ),
                        if (profile
                            .tagline(language.isArabic)
                            .trim()
                            .isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(profile.tagline(language.isArabic)),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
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
                            profile.doctorName(language.isArabic) ??
                                language.choose('د. مصطفى', 'Dr Mustafa'),
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: AppColors.navy,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          if (profile
                                  .doctorTitle(language.isArabic)
                                  ?.isNotEmpty ==
                              true) ...[
                            const SizedBox(height: 4),
                            Text(profile.doctorTitle(language.isArabic)!),
                          ],
                          if (profile.doctorExperienceYears != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              language.isArabic
                                  ? '${profile.doctorExperienceYears} سنة من الخبرة'
                                  : '${profile.doctorExperienceYears} years of experience',
                            ),
                          ],
                          if (about?.isNotEmpty == true) ...[
                            const SizedBox(height: 12),
                            Text(about!),
                          ],
                          for (final qualification in qualifications) ...[
                            const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.verified_outlined,
                                  color: AppColors.turquoiseDark,
                                  size: 19,
                                ),
                                const SizedBox(width: 8),
                                Expanded(child: Text(qualification)),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (snapshot.hasError)
                    Text(
                      language.choose(
                        'تعذر تحميل بعض معلومات العيادة.',
                        'Some clinic information could not be loaded.',
                      ),
                      style: const TextStyle(color: AppColors.muted),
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
