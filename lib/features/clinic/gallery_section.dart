import 'package:material_ui/material_ui.dart';

import '../../core/app_language.dart';
import '../../core/app_theme.dart';
import '../../data/clinic_repository.dart';
import '../../domain/clinic_models.dart';
import '../shared/dental_illustrations.dart';

class ClinicGallerySection extends StatelessWidget {
  const ClinicGallerySection({
    super.key,
    required this.repository,
    required this.language,
  });

  final ClinicRepository repository;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ClinicGalleryItem>>(
      stream: repository.watchGallery(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              language.choose(
                'تعذّر تحميل صور العيادة الآن.',
                'Clinic images are temporarily unavailable.',
              ),
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
            ),
          );
        }
        final items = (snapshot.data ?? const <ClinicGalleryItem>[])
            .where((item) => item.category == 'clinic')
            .toList();
        if (items.isEmpty) return const SizedBox.shrink();
        return LayoutBuilder(
          builder: (context, constraints) {
            final double itemWidth = constraints.maxWidth >= 560
                ? (constraints.maxWidth - 12) / 2
                : constraints.maxWidth;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(2, 18, 2, 10),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.photo_library_outlined,
                        color: AppColors.turquoiseDark,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          language.choose(
                            'من داخل العيادة',
                            'Inside the clinic',
                          ),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                      Text(
                        '${items.length}',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final item in items)
                      SizedBox(
                        width: itemWidth,
                        child: _GalleryCard(item: item, language: language),
                      ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _GalleryCard extends StatelessWidget {
  const _GalleryCard({required this.item, required this.language});

  final ClinicGalleryItem item;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      color: AppColors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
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
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const ColoredBox(
                  color: AppColors.turquoiseWash,
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) => const ColoredBox(
                color: AppColors.turquoiseWash,
                child: Center(
                  child: DentalArchArtwork(
                    width: 100,
                    height: 68,
                    color: AppColors.turquoiseDark,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 11, 12, 13),
            child: Text(
              item.title(language.isArabic),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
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
