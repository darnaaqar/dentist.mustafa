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
    this.hours,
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
  final String? hours;

  String name(bool isArabic) => isArabic ? nameAr : nameEn;
  String specialty(bool isArabic) => isArabic ? specialtyAr : specialtyEn;
  String tagline(bool isArabic) => isArabic ? taglineAr : taglineEn;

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
      hours: data['hours'] as String?,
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
  final String? categoryId;
  final String? categoryNameAr;
  final String? categoryNameEn;
  final String? illustrationKey;

  String name(bool isArabic) => isArabic ? nameAr : nameEn;
  String description(bool isArabic) => isArabic ? descriptionAr : descriptionEn;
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
      categoryId: data['categoryId'] as String?,
      categoryNameAr: data['categoryNameAr'] as String?,
      categoryNameEn: data['categoryNameEn'] as String?,
      illustrationKey: data['illustrationKey'] as String?,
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
  });

  final String id;
  final String patientUid;
  final String serviceId;
  final DateTime preferredStart;
  final AppointmentStatus status;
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
