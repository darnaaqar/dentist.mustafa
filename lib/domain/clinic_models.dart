class ClinicProfile {
  const ClinicProfile({
    required this.nameAr,
    required this.nameEn,
    required this.specialtyAr,
    required this.specialtyEn,
    required this.taglineAr,
    required this.taglineEn,
    this.phone,
    this.whatsApp,
    this.address,
    this.addressAr,
    this.addressEn,
    this.hours,
    this.hoursAr,
    this.hoursEn,
    this.doctorNameAr,
    this.doctorNameEn,
    this.doctorTitleAr,
    this.doctorTitleEn,
    this.doctorAboutAr,
    this.doctorAboutEn,
    this.doctorImageUrl,
    this.doctorExperienceYears,
    this.doctorQualificationsAr = const [],
    this.doctorQualificationsEn = const [],
  });

  final String nameAr;
  final String nameEn;
  final String specialtyAr;
  final String specialtyEn;
  final String taglineAr;
  final String taglineEn;
  final String? phone;
  final String? whatsApp;
  final String? address;
  final String? addressAr;
  final String? addressEn;
  final String? hours;
  final String? hoursAr;
  final String? hoursEn;
  final String? doctorNameAr;
  final String? doctorNameEn;
  final String? doctorTitleAr;
  final String? doctorTitleEn;
  final String? doctorAboutAr;
  final String? doctorAboutEn;
  final String? doctorImageUrl;
  final int? doctorExperienceYears;
  final List<String> doctorQualificationsAr;
  final List<String> doctorQualificationsEn;

  String name(bool isArabic) => isArabic ? nameAr : nameEn;
  String specialty(bool isArabic) => isArabic ? specialtyAr : specialtyEn;
  String tagline(bool isArabic) => isArabic ? taglineAr : taglineEn;
  String? localizedAddress(bool isArabic) =>
      (isArabic ? addressAr : addressEn) ?? address;
  String? localizedHours(bool isArabic) =>
      (isArabic ? hoursAr : hoursEn) ?? hours;
  String? doctorName(bool isArabic) =>
      (isArabic ? doctorNameAr : doctorNameEn)?.trim();
  String? doctorTitle(bool isArabic) =>
      (isArabic ? doctorTitleAr : doctorTitleEn)?.trim();
  String? doctorAbout(bool isArabic) =>
      (isArabic ? doctorAboutAr : doctorAboutEn)?.trim();

  static List<String> _splitList(dynamic value) {
    if (value is List) {
      return value
          .whereType<String>()
          .map((entry) => entry.trim())
          .where((entry) => entry.isNotEmpty)
          .toList();
    }
    if (value is String) {
      return value
          .split('|')
          .map((entry) => entry.trim())
          .where((entry) => entry.isNotEmpty)
          .toList();
    }
    return const [];
  }

  factory ClinicProfile.fromMap(Map<String, dynamic> data) {
    return ClinicProfile(
      nameAr: data['nameAr'] as String? ?? 'عيادة د. مصطفى',
      nameEn: data['nameEn'] as String? ?? 'Dr Mustafa Dental Clinic',
      specialtyAr: data['specialtyAr'] as String? ?? 'طب الأسنان',
      specialtyEn: data['specialtyEn'] as String? ?? 'Dental care',
      taglineAr: data['taglineAr'] as String? ?? '',
      taglineEn: data['taglineEn'] as String? ?? '',
      phone: data['phone'] as String?,
      whatsApp: data['whatsApp'] as String?,
      address: data['address'] as String?,
      addressAr: data['addressAr'] as String?,
      addressEn: data['addressEn'] as String?,
      hours: data['hours'] as String?,
      hoursAr: data['hoursAr'] as String?,
      hoursEn: data['hoursEn'] as String?,
      doctorNameAr: data['doctorNameAr'] as String?,
      doctorNameEn: data['doctorNameEn'] as String?,
      doctorTitleAr: data['doctorTitleAr'] as String?,
      doctorTitleEn: data['doctorTitleEn'] as String?,
      doctorAboutAr: data['doctorAboutAr'] as String?,
      doctorAboutEn: data['doctorAboutEn'] as String?,
      doctorImageUrl: data['doctorImageUrl'] as String?,
      doctorExperienceYears: data['doctorExperienceYears'] as int?,
      doctorQualificationsAr: _splitList(data['doctorQualificationsAr']),
      doctorQualificationsEn: _splitList(data['doctorQualificationsEn']),
    );
  }
}

class ClinicService {
  const ClinicService({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.sortOrder,
    this.durationMinutes,
    this.priceLabelAr,
    this.priceLabelEn,
    this.detailsAr,
    this.detailsEn,
    this.benefitsAr = const [],
    this.benefitsEn = const [],
    this.imageUrl,
    this.imageUrls = const [],
    this.categoryId,
    this.categoryNameAr,
    this.categoryNameEn,
    this.illustrationKey,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final String descriptionAr;
  final String descriptionEn;
  final int sortOrder;
  final int? durationMinutes;
  final String? priceLabelAr;
  final String? priceLabelEn;
  final String? detailsAr;
  final String? detailsEn;
  final List<String> benefitsAr;
  final List<String> benefitsEn;
  final String? imageUrl;
  final List<String> imageUrls;
  final String? categoryId;
  final String? categoryNameAr;
  final String? categoryNameEn;
  final String? illustrationKey;

  String name(bool isArabic) => isArabic ? nameAr : nameEn;
  String description(bool isArabic) => isArabic ? descriptionAr : descriptionEn;
  String? details(bool isArabic) => isArabic ? detailsAr : detailsEn;
  List<String> benefits(bool isArabic) => isArabic ? benefitsAr : benefitsEn;
  String? priceLabel(bool isArabic) => isArabic ? priceLabelAr : priceLabelEn;
  String categoryName(bool isArabic) {
    final localizedName = isArabic ? categoryNameAr : categoryNameEn;
    if (localizedName?.trim().isNotEmpty == true) return localizedName!.trim();
    return isArabic ? 'خدمات أخرى' : 'Other services';
  }

  String get groupId =>
      categoryId?.trim().isNotEmpty == true ? categoryId!.trim() : 'other';

  String get artworkKey =>
      illustrationKey?.trim().isNotEmpty == true ? illustrationKey!.trim() : id;

  List<String> get galleryImages {
    final urls = imageUrls
        .map((url) => url.trim())
        .where((url) => url.isNotEmpty)
        .toList();
    if (urls.isNotEmpty) return urls;
    final url = imageUrl?.trim();
    return url == null || url.isEmpty ? const [] : [url];
  }

  factory ClinicService.fromMap(String id, Map<String, dynamic> data) {
    return ClinicService(
      id: id,
      nameAr: data['nameAr'] as String? ?? '',
      nameEn: data['nameEn'] as String? ?? '',
      descriptionAr: data['descriptionAr'] as String? ?? '',
      descriptionEn: data['descriptionEn'] as String? ?? '',
      sortOrder: data['sortOrder'] as int? ?? 0,
      durationMinutes: data['durationMinutes'] as int?,
      priceLabelAr: data['priceLabelAr'] as String?,
      priceLabelEn: data['priceLabelEn'] as String?,
      detailsAr: data['detailsAr'] as String?,
      detailsEn: data['detailsEn'] as String?,
      benefitsAr: ClinicProfile._splitList(data['benefitsAr']),
      benefitsEn: ClinicProfile._splitList(data['benefitsEn']),
      imageUrl: data['imageUrl'] as String?,
      imageUrls:
          (data['imageUrls'] as List?)?.whereType<String>().toList() ??
          const [],
      categoryId: data['categoryId'] as String?,
      categoryNameAr: data['categoryNameAr'] as String?,
      categoryNameEn: data['categoryNameEn'] as String?,
      illustrationKey: data['illustrationKey'] as String?,
    );
  }
}

class ClinicGalleryItem {
  const ClinicGalleryItem({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.category,
    required this.sortOrder,
    required this.imageUrl,
    this.serviceId,
  });

  final String id;
  final String titleAr;
  final String titleEn;
  final String category;
  final int sortOrder;
  final String imageUrl;
  final String? serviceId;

  String title(bool isArabic) => isArabic ? titleAr : titleEn;

  factory ClinicGalleryItem.fromMap(String id, Map<String, dynamic> data) {
    return ClinicGalleryItem(
      id: id,
      titleAr: data['titleAr'] as String? ?? '',
      titleEn: data['titleEn'] as String? ?? '',
      category: data['category'] as String? ?? 'clinic',
      sortOrder: data['sortOrder'] as int? ?? 0,
      imageUrl: data['imageUrl'] as String? ?? '',
      serviceId: data['serviceId'] as String?,
    );
  }
}

enum AppointmentStatus { pending, confirmed, declined, cancelled, completed }

class ClinicAppointment {
  const ClinicAppointment({
    required this.id,
    required this.patientUid,
    required this.serviceId,
    required this.preferredStart,
    required this.status,
    this.patientName,
    this.patientEmail,
  });

  final String id;
  final String patientUid;
  final String serviceId;
  final DateTime preferredStart;
  final AppointmentStatus status;
  final String? patientName;
  final String? patientEmail;
}

class ClinicUser {
  const ClinicUser({
    required this.uid,
    required this.email,
    this.displayName,
    this.isAdmin = false,
    this.isDemo = false,
  });

  final String uid;
  final String email;
  final String? displayName;
  final bool isAdmin;
  final bool isDemo;
}
