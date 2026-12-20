import 'package:material_ui/material_ui.dart';

import '../../core/app_language.dart';
import '../../core/app_theme.dart';
import '../../data/clinic_repository.dart';
import '../../domain/clinic_models.dart';
import '../shared/dental_illustrations.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({
    super.key,
    required this.clinicRepository,
    required this.language,
    required this.onBookAppointment,
    this.favoriteIds = const {},
    this.onToggleFavorite,
    this.favoritesOnly = false,
  });

  final ClinicRepository clinicRepository;
  final AppLanguage language;
  final VoidCallback onBookAppointment;
  final Set<String> favoriteIds;
  final ValueChanged<String>? onToggleFavorite;
  final bool favoritesOnly;

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final language = widget.language;
    final clinicRepository = widget.clinicRepository;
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
            final services = (snapshot.data ?? const <ClinicService>[])
                .where(
                  (service) =>
                      !widget.favoritesOnly ||
                      widget.favoriteIds.contains(service.id),
                )
                .toList();
            if (services.isEmpty) {
              return _StateMessage(
                icon: Icons.medical_services_outlined,
                title: widget.favoritesOnly
                    ? language.choose(
                        'لا توجد خدمات مفضلة',
                        'No favorite services yet',
                      )
                    : isArabic
                    ? 'الخدمات قيد الإعداد'
                    : 'Services are being set up',
                body: widget.favoritesOnly
                    ? language.choose(
                        'اختر النجمة بجانب الخدمة لإضافتها.',
                        'Select the star on a service to add it here.',
                      )
                    : isArabic
                    ? 'ستظهر الخدمات هنا بعد أن تضيفها العيادة.'
                    : 'The clinic will add its services here.',
              );
            }
            final groups = _groupServices(services);
            final selectedCategory =
                groups.any(
                  (group) => group.services.first.groupId == _selectedCategory,
                )
                ? _selectedCategory
                : null;
            return ListView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
              children: [
                _ServicesHeader(language: language),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          label: Text(language.choose('الكل', 'All')),
                          selected: selectedCategory == null,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = null),
                        ),
                      ),
                      for (final group in groups)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: ChoiceChip(
                            label: Text(
                              group.services.first.categoryName(isArabic),
                            ),
                            selected:
                                selectedCategory ==
                                group.services.first.groupId,
                            onSelected: (_) => setState(
                              () => _selectedCategory =
                                  group.services.first.groupId,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                for (final group in groups.where(
                  (group) =>
                      selectedCategory == null ||
                      group.services.first.groupId == selectedCategory,
                )) ...[
                  _CategoryHeading(group: group, language: language),
                  for (final service in group.services)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ServiceTile(
                        service: service,
                        language: language,
                        onBook: widget.onBookAppointment,
                        canBook: !clinicRepository.isReadOnly,
                        isFavorite: widget.favoriteIds.contains(service.id),
                        onToggleFavorite: widget.onToggleFavorite == null
                            ? null
                            : () => widget.onToggleFavorite!(service.id),
                      ),
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ServicesHeader extends StatelessWidget {
  const _ServicesHeader({required this.language});

  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final bool isArabic = language.isArabic;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsetsDirectional.fromSTEB(18, 18, 12, 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [AppColors.navy, AppColors.navyDeep],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  isArabic ? 'رعاية تبدأ بالاهتمام' : 'Care shaped around you',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.turquoise,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  language.choose('خدمات العيادة', 'Clinic services'),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  isArabic
                      ? 'اختر الخدمة لبدء طلب موعد.'
                      : 'Choose a service to request an appointment.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.white.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          DentalArchArtwork(width: 126, height: 96, color: AppColors.turquoise),
        ],
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({
    required this.service,
    required this.language,
    required this.onBook,
    required this.canBook,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  final ClinicService service;
  final AppLanguage language;
  final VoidCallback onBook;
  final bool canBook;
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final bool isArabic = language.isArabic;
    final images = service.galleryImages;
    const illustratedServices = {
      'laser_whitening',
      'clear_aligners',
      'digital_implants',
      'root_canal',
      'veneers_smile_design',
      'cosmetic_fillings',
    };
    final assetPath = illustratedServices.contains(service.id)
        ? 'assets/images/service_${service.id}.jpg'
        : null;
    final benefits = service.benefits(isArabic);
    final illustration = DentalServiceIcon(
      artworkKey: service.artworkKey,
      label: service.name(isArabic),
      size: 44,
    );
    return Card(
      color: AppColors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (images.isNotEmpty || assetPath != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: images.isNotEmpty
                      ? PageView.builder(
                          itemCount: images.length,
                          itemBuilder: (context, index) => Image.network(
                            images[index],
                            fit: BoxFit.cover,
                            semanticLabel: service.name(isArabic),
                            errorBuilder: (_, _, _) => assetPath != null
                                ? Image.asset(assetPath, fit: BoxFit.cover)
                                : ColoredBox(
                                    color: AppColors.turquoiseWash,
                                    child: Center(child: illustration),
                                  ),
                          ),
                        )
                      : Image.asset(
                          assetPath!,
                          fit: BoxFit.cover,
                          semanticLabel: service.name(isArabic),
                        ),
                ),
              ),
              if (images.length > 1)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    language.choose('اسحب لعرض الصور', 'Swipe to view images'),
                    style: Theme.of(
                      context,
                    ).textTheme.labelSmall?.copyWith(color: AppColors.muted),
                  ),
                ),
              const SizedBox(height: 14),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.turquoiseWash,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: illustration,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.name(isArabic),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        service.description(isArabic),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                      if (service.details(isArabic)?.trim().isNotEmpty ==
                          true) ...[
                        const SizedBox(height: 4),
                        Text(
                          service.details(isArabic)!.trim(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.muted),
                        ),
                      ],
                      if (benefits.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          language.choose('أبرز النقاط', 'Highlights'),
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            for (final benefit in benefits.take(4))
                              Chip(
                                avatar: const Icon(
                                  Icons.check_circle_outline,
                                  size: 15,
                                  color: AppColors.turquoiseDark,
                                ),
                                label: Text(benefit),
                                labelStyle: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(color: AppColors.navy),
                                backgroundColor: AppColors.surfaceTint,
                                side: BorderSide.none,
                                visualDensity: VisualDensity.compact,
                              ),
                          ],
                        ),
                      ],
                      if (service.durationMinutes != null ||
                          service.priceLabel(isArabic)?.isNotEmpty == true) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            if (service.durationMinutes != null)
                              _ServiceDetailChip(
                                icon: Icons.schedule_outlined,
                                label: isArabic
                                    ? '${service.durationMinutes} دقيقة تقريباً'
                                    : 'About ${service.durationMinutes} min',
                              ),
                            if (service.priceLabel(isArabic)?.isNotEmpty ==
                                true)
                              _ServiceDetailChip(
                                icon: Icons.payments_outlined,
                                label: service.priceLabel(isArabic)!,
                              ),
                          ],
                        ),
                      ],
                      if (canBook) ...[
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: onBook,
                          icon: const Icon(
                            Icons.calendar_month_outlined,
                            size: 18,
                          ),
                          label: Text(
                            language.choose('اطلب موعداً', 'Request a time'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (onToggleFavorite != null)
                  IconButton(
                    onPressed: onToggleFavorite,
                    tooltip: isFavorite
                        ? language.choose('إزالة من المفضلة', 'Remove favorite')
                        : language.choose('إضافة للمفضلة', 'Add favorite'),
                    icon: Icon(
                      isFavorite ? Icons.star : Icons.star_border,
                      color: AppColors.turquoiseDark,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceGroup {
  const _ServiceGroup({required this.services});

  final List<ClinicService> services;
}

List<_ServiceGroup> _groupServices(List<ClinicService> services) {
  final sorted = [...services]
    ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  final groups = <String, _ServiceGroup>{};
  for (final service in sorted) {
    final id = service.groupId;
    final group = groups.putIfAbsent(
      id,
      () => _ServiceGroup(services: <ClinicService>[]),
    );
    group.services.add(service);
  }
  return groups.values.toList();
}

class _CategoryHeading extends StatelessWidget {
  const _CategoryHeading({required this.group, required this.language});

  final _ServiceGroup group;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final title = group.services.first.categoryName(language.isArabic);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(2, 14, 2, 10),
      child: Row(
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.turquoiseWash,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${group.services.length}',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceDetailChip extends StatelessWidget {
  const _ServiceDetailChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 16, color: AppColors.turquoiseDark),
      label: Text(label),
      labelStyle: Theme.of(
        context,
      ).textTheme.labelSmall?.copyWith(color: AppColors.navy),
      backgroundColor: AppColors.surfaceTint,
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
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
