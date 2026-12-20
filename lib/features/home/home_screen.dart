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
    required this.onAboutUs,
    required this.onContact,
    required this.onLocation,
  });

  final AuthController auth;
  final ClinicRepository clinicRepository;
  final AppLanguage language;
  final VoidCallback onBookAppointment;
  final VoidCallback onViewServices;
  final VoidCallback onAboutUs;
  final VoidCallback onContact;
  final VoidCallback onLocation;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<ClinicProfile> _profile;
  final GlobalKey _galleryKey = GlobalKey();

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
                      const SizedBox(height: 20),
                      _QuickActions(
                        language: widget.language,
                        onServices: widget.onViewServices,
                        onAboutUs: widget.onAboutUs,
                        onContact: widget.onContact,
                        onLocation: widget.onLocation,
                        onGallery: () {
                          final target = _galleryKey.currentContext;
                          if (target != null) {
                            Scrollable.ensureVisible(
                              target,
                              duration: const Duration(milliseconds: 300),
                            );
                          }
                        },
                        onAppointment: widget.clinicRepository.isReadOnly
                            ? widget.onViewServices
                            : widget.onBookAppointment,
                        readOnly: widget.clinicRepository.isReadOnly,
                      ),
                      const SizedBox(height: 18),
                      _MissionBanner(language: widget.language),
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
                        key: _galleryKey,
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

class _MissionBanner extends StatelessWidget {
  const _MissionBanner({required this.language});

  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE5F5FF), Color(0xFFBCE5FF), Color(0xFFE5F5FF)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        language.choose(
          'صحة أسنانك هي رسالتنا',
          'Your dental health, our mission',
        ),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: AppColors.navy,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.language,
    required this.onServices,
    required this.onAboutUs,
    required this.onContact,
    required this.onLocation,
    required this.onGallery,
    required this.onAppointment,
    required this.readOnly,
  });

  final AppLanguage language;
  final VoidCallback onServices;
  final VoidCallback onAboutUs;
  final VoidCallback onContact;
  final VoidCallback onLocation;
  final VoidCallback onGallery;
  final VoidCallback onAppointment;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    Widget action(IconData icon, String label, VoidCallback onTap) => Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Material(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          elevation: 2,
          shadowColor: const Color(0xFFB7D1EF),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
              child: Column(
                children: [
                  Icon(icon, color: AppColors.turquoise, size: 30),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            action(
              Icons.medical_services_outlined,
              language.choose('خدماتنا', 'Our care'),
              onServices,
            ),
            action(
              Icons.info_outline,
              language.choose('عن العيادة', 'About us'),
              onAboutUs,
            ),
            action(
              Icons.phone_outlined,
              language.choose('التواصل', 'Contact'),
              onContact,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            action(
              Icons.location_on_outlined,
              language.choose('الموقع', 'Location'),
              onLocation,
            ),
            action(
              Icons.photo_library_outlined,
              language.choose('صور العيادة', 'Gallery'),
              onGallery,
            ),
            action(
              Icons.calendar_month_outlined,
              readOnly
                  ? language.choose('استكشف', 'Explore')
                  : language.choose('حجز موعد', 'Book a visit'),
              onAppointment,
            ),
          ],
        ),
      ],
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
    final String? doctorName = profile.doctorName(language.isArabic);
    final String? doctorTitle = profile.doctorTitle(language.isArabic);
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: const AssetImage('assets/images/stitch_clinic_background.png'),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.white.withValues(alpha: 0.48),
            BlendMode.srcOver,
          ),
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFD4E5F7)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const DentalToothMark(size: 38),
                      const SizedBox(height: 12),
                      Text(
                        doctorName?.isNotEmpty == true
                            ? doctorName!
                            : profile.name(language.isArabic),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        language.choose(
                          'ابتسامة صحية\nلحياة أجمل',
                          'A healthy smile\nfor a brighter life',
                        ),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.turquoiseDark,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Image.asset(
                        'assets/images/stitch_tooth.png',
                        height: 90,
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        doctorTitle?.isNotEmpty == true
                            ? doctorTitle!
                            : profile.specialty(language.isArabic),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.turquoiseDark,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Flexible(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (bounds) => const RadialGradient(
                        center: Alignment(0, -0.1),
                        radius: 0.85,
                        colors: [
                          Colors.black,
                          Colors.black,
                          Colors.transparent,
                        ],
                        stops: [0, 0.64, 1],
                      ).createShader(bounds),
                      child: Image.asset(
                        'assets/images/doctor_mustafa.png',
                        width: 180,
                        height: 260,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        semanticLabel: language.choose(
                          'صورة الطبيب',
                          'Doctor portrait',
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0B3B8C), Color(0xFF0077E6)],
                ),
                borderRadius: BorderRadius.circular(28),
              ),
              child: FilledButton.icon(
                onPressed: onBook,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: AppColors.white,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                icon: Icon(
                  canRequestAppointment
                      ? Icons.calendar_month_outlined
                      : Icons.medical_services_outlined,
                ),
                label: Text(
                  canRequestAppointment
                      ? language.choose('اطلب موعداً', 'Request an appointment')
                      : language.choose('استعرض الخدمات', 'Explore services'),
                ),
              ),
            ),
          ],
        ),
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
          final imageUrl = service.galleryImages.firstOrNull;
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
                      child: imageUrl?.isNotEmpty == true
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
