import 'package:material_ui/material_ui.dart';

import '../../core/app_language.dart';
import '../../core/app_theme.dart';
import '../../data/auth_controller.dart';
import '../../data/clinic_repository.dart';
import '../../domain/clinic_models.dart';
import '../shared/dental_illustrations.dart';
import '../clinic/gallery_section.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.auth,
    required this.clinicRepository,
    required this.language,
    required this.onBookAppointment,
    required this.onViewServices,
  });

  final AuthController auth;
  final ClinicRepository clinicRepository;
  final AppLanguage language;
  final VoidCallback onBookAppointment;
  final VoidCallback onViewServices;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<ClinicProfile> _profile;

  bool get isArabic => widget.language.isArabic;

  @override
  void initState() {
    super.initState();
    _profile = widget.clinicRepository.getClinicProfile();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clinicRepository != widget.clinicRepository) {
      _profile = widget.clinicRepository.getClinicProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ClinicProfile>(
      future: _profile,
      builder: (context, snapshot) {
        final ClinicProfile profile =
            snapshot.data ??
            const ClinicProfile(
              nameAr: 'عيادة د. مصطفى',
              nameEn: 'Dr Mustafa Dental Clinic',
              specialtyAr: 'طب الأسنان',
              specialtyEn: 'Dental care',
              taglineAr: '',
              taglineEn: '',
            );
        return LayoutBuilder(
          builder: (context, constraints) {
            final double maxWidth = constraints.maxWidth >= 760 ? 720 : 600;
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Greeting(
                        language: widget.language,
                        displayName: widget.auth.currentUser?.displayName,
                      ),
                      const SizedBox(height: 18),
                      _DoctorHero(
                        profile: profile,
                        language: widget.language,
                        onBook: widget.clinicRepository.isReadOnly
                            ? widget.onViewServices
                            : widget.onBookAppointment,
                        canRequestAppointment:
                            !widget.clinicRepository.isReadOnly,
                      ),
                      const SizedBox(height: 28),
                      _SectionHeader(
                        title: isArabic ? 'خدمات العيادة' : 'Clinic services',
                        actionLabel: isArabic ? 'عرض الكل' : 'View all',
                        onPressed: widget.onViewServices,
                      ),
                      const SizedBox(height: 12),
                      StreamBuilder<List<ClinicService>>(
                        stream: widget.clinicRepository.watchActiveServices(),
                        builder: (context, servicesSnapshot) {
                          if (servicesSnapshot.hasError) {
                            return _InlineMessage(
                              message: isArabic
                                  ? 'تعذّر تحميل الخدمات الآن.'
                                  : 'Services could not be loaded right now.',
                            );
                          }
                          if (servicesSnapshot.connectionState ==
                                  ConnectionState.waiting &&
                              !servicesSnapshot.hasData) {
                            return const _ServiceLoadingRow();
                          }
                          final services = servicesSnapshot.data ?? const [];
                          if (services.isEmpty) {
                            return _InlineMessage(
                              message: isArabic
                                  ? 'ستظهر الخدمات بعد إعدادها للعيادة.'
                                  : 'Services will appear after the clinic adds them.',
                            );
                          }
                          return _ServicePreview(
                            services: services.take(3).toList(),
                            language: widget.language,
                            onTap: widget.onViewServices,
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                      _AppointmentHint(
                        language: widget.language,
                        signedIn: widget.auth.isSignedIn,
                        readOnly: widget.clinicRepository.isReadOnly,
                        onBook: widget.clinicRepository.isReadOnly
                            ? widget.onViewServices
                            : widget.onBookAppointment,
                      ),
                      ClinicGallerySection(
                        repository: widget.clinicRepository,
                        language: widget.language,
                      ),
                      if (snapshot.hasError) ...[
                        const SizedBox(height: 12),
                        _InlineMessage(
                          message: isArabic
                              ? 'معلومات العيادة مؤقتاً غير متاحة.'
                              : 'Clinic details are temporarily unavailable.',
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.language, required this.displayName});

  final AppLanguage language;
  final String? displayName;

  @override
  Widget build(BuildContext context) {
    final String greeting = language.choose('مرحباً', 'Welcome');
    final String? name = displayName?.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name == null || name.isEmpty ? greeting : '$greeting، $name',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppColors.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          language.choose(
            'رعاية أسنانك تبدأ من هنا',
            'Care for your smile starts here',
          ),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: AppColors.navy,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _DoctorHero extends StatelessWidget {
  const _DoctorHero({
    required this.profile,
    required this.language,
    required this.onBook,
    required this.canRequestAppointment,
  });

  final ClinicProfile profile;
  final AppLanguage language;
  final VoidCallback onBook;
  final bool canRequestAppointment;

  @override
  Widget build(BuildContext context) {
    final String? imageUrl = profile.doctorImageUrl?.trim();
    final String? doctorName = profile.doctorName(language.isArabic);
    final String? doctorTitle = profile.doctorTitle(language.isArabic);
    final String? doctorAbout = profile.doctorAbout(language.isArabic);
    final String tagline = doctorAbout?.isNotEmpty == true
        ? doctorAbout!
        : profile.tagline(language.isArabic);
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [AppColors.navy, AppColors.navyDeep],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Align(
              alignment: Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: 0.53,
                heightFactor: 1,
                child: imageUrl?.isNotEmpty == true
                    ? Image.network(
                        imageUrl!,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        errorBuilder: (context, error, stackTrace) =>
                            Image.asset(
                              'assets/images/doctor_mustafa.png',
                              fit: BoxFit.cover,
                              alignment: Alignment.topCenter,
                            ),
                      )
                    : Image.asset(
                        'assets/images/doctor_mustafa.png',
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        semanticLabel: language.choose(
                          'صورة الطبيب',
                          'Doctor portrait',
                        ),
                        errorBuilder: (context, error, stackTrace) =>
                            const ColoredBox(color: AppColors.navyDeep),
                      ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    AppColors.navy,
                    AppColors.navy.withValues(alpha: 0.94),
                    AppColors.navy.withValues(alpha: 0.12),
                  ],
                  stops: const [0, 0.49, 1],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 210),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    doctorName?.isNotEmpty == true
                        ? doctorName!
                        : profile.name(language.isArabic),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    doctorTitle?.isNotEmpty == true
                        ? doctorTitle!
                        : profile.specialty(language.isArabic),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.white.withValues(alpha: 0.86),
                    ),
                  ),
                  if (tagline.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 245),
                      child: Text(
                        tagline,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: onBook,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.turquoise,
                      foregroundColor: AppColors.navy,
                      minimumSize: const Size(0, 48),
                    ),
                    icon: Icon(
                      canRequestAppointment
                          ? Icons.calendar_month_outlined
                          : Icons.medical_services_outlined,
                    ),
                    label: Text(
                      canRequestAppointment
                          ? language.choose(
                              'اطلب موعداً',
                              'Request an appointment',
                            )
                          : language.choose(
                              'استعرض الخدمات',
                              'Explore services',
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onPressed,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        TextButton(onPressed: onPressed, child: Text(actionLabel)),
      ],
    );
  }
}

class _ServicePreview extends StatelessWidget {
  const _ServicePreview({
    required this.services,
    required this.language,
    required this.onTap,
  });

  final List<ClinicService> services;
  final AppLanguage language;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 210,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: services.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final service = services[index];
          final imageUrl = service.imageUrl?.trim();
          final luxuryImage = luxuryServiceImage(service.id);
          return SizedBox(
            width: 186,
            child: Material(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: luxuryImage != null
                          ? Image.asset(
                              luxuryImage,
                              fit: BoxFit.cover,
                              semanticLabel: service.name(language.isArabic),
                            )
                          : imageUrl?.isNotEmpty == true
                          ? Image.network(
                              imageUrl!,
                              fit: BoxFit.cover,
                              semanticLabel: service.name(language.isArabic),
                              errorBuilder: (_, _, _) =>
                                  _previewFallback(service),
                            )
                          : _previewFallback(service),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Text(
                        service.name(language.isArabic),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _previewFallback(ClinicService service) => ColoredBox(
    color: AppColors.turquoiseWash,
    child: Center(
      child: DentalServiceIcon(
        artworkKey: service.artworkKey,
        label: service.name(language.isArabic),
        size: 54,
      ),
    ),
  );
}

class _ServiceLoadingRow extends StatelessWidget {
  const _ServiceLoadingRow();

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: AlignmentDirectional.centerStart,
      child: SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }
}

class _InlineMessage extends StatelessWidget {
  const _InlineMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
    );
  }
}

class _AppointmentHint extends StatelessWidget {
  const _AppointmentHint({
    required this.language,
    required this.signedIn,
    required this.readOnly,
    required this.onBook,
  });

  final AppLanguage language;
  final bool signedIn;
  final bool readOnly;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Icon(
            readOnly
                ? Icons.medical_services_outlined
                : Icons.event_available_outlined,
            color: AppColors.turquoiseDark,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              readOnly
                  ? language.choose(
                      'استكشف خدمات العيادة',
                      'Explore clinic services',
                    )
                  : signedIn
                  ? language.choose(
                      'تابع طلبات مواعيدك',
                      'Track your appointment requests',
                    )
                  : language.choose(
                      'سجّل الدخول لطلب موعد ومتابعته',
                      'Sign in to request and track an appointment',
                    ),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            onPressed: onBook,
            tooltip: language.choose('المواعيد', 'Appointments'),
            icon: const Icon(Icons.arrow_forward_rounded),
          ),
        ],
      ),
    );
  }
}
