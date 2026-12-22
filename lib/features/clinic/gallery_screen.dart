import 'package:material_ui/material_ui.dart';

import '../../core/app_language.dart';
import '../../core/app_theme.dart';
import '../../data/clinic_repository.dart';
import '../../domain/clinic_models.dart';

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({
    super.key,
    required this.clinicRepository,
    required this.language,
  });

  final ClinicRepository clinicRepository;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(language.choose('معرض الصور', 'Gallery'))),
      body: StreamBuilder<List<ClinicGalleryItem>>(
        stream: clinicRepository.watchGallery(),
        builder: (context, gallerySnapshot) {
          return StreamBuilder<List<ClinicService>>(
            stream: clinicRepository.watchActiveServices(),
            builder: (context, servicesSnapshot) {
              if (gallerySnapshot.hasError || servicesSnapshot.hasError) {
                return _GalleryMessage(
                  text: language.choose(
                    'تعذر تحميل الصور. تحقق من الاتصال وحاول مرة أخرى.',
                    'Could not load images. Check your connection and try again.',
                  ),
                );
              }
              if (gallerySnapshot.connectionState == ConnectionState.waiting &&
                  servicesSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final items = gallerySnapshot.data ?? const <ClinicGalleryItem>[];
              final clinicImages = items
                  .where((item) => item.category == 'clinic')
                  .toList();
              final serviceImages = items
                  .where((item) => item.category == 'service')
                  .toList();
              final services = servicesSnapshot.data ?? const <ClinicService>[];
              final serviceById = {
                for (final service in services) service.id: service,
              };
              final imagesByService = <String, List<ClinicGalleryItem>>{};
              for (final image in serviceImages) {
                final serviceId = image.serviceId;
                if (serviceId == null || !serviceById.containsKey(serviceId)) {
                  continue;
                }
                imagesByService.putIfAbsent(serviceId, () => []).add(image);
              }
              final serviceIds = imagesByService.keys.toList()
                ..sort(
                  (a, b) => serviceById[a]!.sortOrder.compareTo(
                    serviceById[b]!.sortOrder,
                  ),
                );
              if (clinicImages.isEmpty && serviceIds.isEmpty) {
                return _GalleryMessage(
                  text: language.choose(
                    'لا توجد صور متاحة حالياً.',
                    'No images are available yet.',
                  ),
                );
              }
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
                    children: [
                      if (clinicImages.isNotEmpty) ...[
                        _GalleryHeading(
                          language.choose('العيادة', 'The clinic'),
                        ),
                        for (final item in clinicImages)
                          _ClinicImageTile(item: item, language: language),
                      ],
                      if (serviceIds.isNotEmpty) ...[
                        _GalleryHeading(
                          language.choose('صور الخدمات', 'Service images'),
                        ),
                        for (final serviceId in serviceIds)
                          _ServiceImageGallery(
                            service: serviceById[serviceId]!,
                            images: imagesByService[serviceId]!,
                            language: language,
                          ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _GalleryHeading extends StatelessWidget {
  const _GalleryHeading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(2, 12, 2, 10),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: AppColors.navy,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _ClinicImageTile extends StatelessWidget {
  const _ClinicImageTile({required this.item, required this.language});

  final ClinicGalleryItem item;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      color: AppColors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Image.network(
              item.imageUrl,
              fit: BoxFit.cover,
              semanticLabel: item.title(language.isArabic),
              errorBuilder: (_, _, _) => _ImageFallback(language: language),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(item.title(language.isArabic)),
          ),
        ],
      ),
    );
  }
}

class _ServiceImageGallery extends StatelessWidget {
  const _ServiceImageGallery({
    required this.service,
    required this.images,
    required this.language,
  });

  final ClinicService service;
  final List<ClinicGalleryItem> images;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 190,
            child: PageView.builder(
              itemCount: images.length,
              itemBuilder: (context, index) => Image.network(
                images[index].imageUrl,
                fit: BoxFit.cover,
                semanticLabel: service.name(language.isArabic),
                loadingBuilder: (context, child, progress) => progress == null
                    ? child
                    : const ColoredBox(
                        color: AppColors.turquoiseWash,
                        child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                errorBuilder: (_, _, _) => _ImageFallback(language: language),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 6),
            child: Text(
              service.name(language.isArabic),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 14, 12),
            child: Text(
              language.choose(
                'اسحب لعرض ${images.length} صور',
                'Swipe to view ${images.length} images',
              ),
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback({required this.language});

  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.turquoiseWash,
      child: Center(
        child: Text(
          language.choose('الصورة غير متاحة', 'Image unavailable'),
          style: const TextStyle(color: AppColors.navy),
        ),
      ),
    );
  }
}

class _GalleryMessage extends StatelessWidget {
  const _GalleryMessage({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.photo_library_outlined,
              size: 48,
              color: AppColors.turquoiseDark,
            ),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
