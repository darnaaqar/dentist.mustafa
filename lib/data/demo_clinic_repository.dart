import 'dart:async';

import '../domain/clinic_models.dart';
import 'clinic_repository.dart';

class DemoClinicRepository implements ClinicRepository {
  DemoClinicRepository();

  @override
  bool get isReadOnly => false;

  final List<ClinicAppointment> _appointments = [];
  final Map<String, Set<String>> _favoriteServiceIds = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  Future<Set<String>> getFavoriteServiceIds(String uid) async =>
      Set<String>.of(_favoriteServiceIds[uid] ?? const {});

  @override
  Future<void> addFavoriteService(String uid, String serviceId) async {
    _favoriteServiceIds.putIfAbsent(uid, () => <String>{}).add(serviceId);
  }

  @override
  Future<void> removeFavoriteService(String uid, String serviceId) async {
    _favoriteServiceIds[uid]?.remove(serviceId);
  }

  static const List<ClinicService> _services = [
    ClinicService(
      id: 'consultation',
      nameAr: 'فحص الأسنان',
      nameEn: 'Dental check-up',
      descriptionAr: 'طلب موعد للفحص الدوري والتقييم.',
      descriptionEn: 'Request a routine check-up appointment.',
      sortOrder: 1,
      categoryId: 'prevention',
      categoryNameAr: 'الفحص والوقاية',
      categoryNameEn: 'Check-ups and prevention',
      illustrationKey: 'consultation',
    ),
    ClinicService(
      id: 'cleaning',
      nameAr: 'تنظيف الأسنان',
      nameEn: 'Dental cleaning',
      descriptionAr: 'طلب موعد لخدمات تنظيف الأسنان.',
      descriptionEn: 'Request an appointment for a cleaning service.',
      sortOrder: 2,
      categoryId: 'prevention',
      categoryNameAr: 'الفحص والوقاية',
      categoryNameEn: 'Check-ups and prevention',
      illustrationKey: 'cleaning',
    ),
    ClinicService(
      id: 'cosmetic',
      nameAr: 'استشارة تجميلية',
      nameEn: 'Cosmetic consultation',
      descriptionAr: 'تحدث مع العيادة عن خياراتك المتاحة.',
      descriptionEn: 'Ask the clinic about available options.',
      sortOrder: 3,
      categoryId: 'smile',
      categoryNameAr: 'تجميل الابتسامة',
      categoryNameEn: 'Smile design',
      illustrationKey: 'cosmetic',
    ),
    ClinicService(
      id: 'filling',
      nameAr: 'حشوات الأسنان',
      nameEn: 'Dental fillings',
      descriptionAr: 'استفسر عن خيارات ترميم الأسنان بعد الفحص.',
      descriptionEn: 'Ask about tooth restoration options after an exam.',
      sortOrder: 4,
      categoryId: 'restorative',
      categoryNameAr: 'ترميم الأسنان',
      categoryNameEn: 'Restorative care',
      illustrationKey: 'filling',
    ),
    ClinicService(
      id: 'root_canal',
      nameAr: 'استشارة علاج العصب',
      nameEn: 'Root canal consultation',
      descriptionAr: 'احجز تقييماً لمناقشة الخيارات المناسبة لحالتك.',
      descriptionEn: 'Request an assessment to discuss suitable options.',
      sortOrder: 5,
      categoryId: 'restorative',
      categoryNameAr: 'ترميم الأسنان',
      categoryNameEn: 'Restorative care',
      illustrationKey: 'root_canal',
    ),
    ClinicService(
      id: 'crowns_bridges',
      nameAr: 'التيجان والجسور',
      nameEn: 'Crowns and bridges',
      descriptionAr: 'تعرف على الخيارات بعد تقييم طبيب الأسنان.',
      descriptionEn: 'Explore options after a dentist assessment.',
      sortOrder: 6,
      categoryId: 'restorative',
      categoryNameAr: 'ترميم الأسنان',
      categoryNameEn: 'Restorative care',
      illustrationKey: 'crowns_bridges',
    ),
    ClinicService(
      id: 'extraction',
      nameAr: 'استشارة خلع الأسنان',
      nameEn: 'Tooth extraction consultation',
      descriptionAr: 'اطلب تقييماً سريرياً قبل تحديد الإجراء المناسب.',
      descriptionEn: 'Request an assessment before deciding on a procedure.',
      sortOrder: 7,
      categoryId: 'restorative',
      categoryNameAr: 'ترميم الأسنان',
      categoryNameEn: 'Restorative care',
      illustrationKey: 'extraction',
    ),
    ClinicService(
      id: 'orthodontics',
      nameAr: 'استشارة تقويم الأسنان',
      nameEn: 'Orthodontic consultation',
      descriptionAr: 'ناقش خيارات التقويم وخطوات التقييم الأولي.',
      descriptionEn: 'Discuss orthodontic options and an initial assessment.',
      sortOrder: 8,
      categoryId: 'smile',
      categoryNameAr: 'تجميل الابتسامة',
      categoryNameEn: 'Smile design',
      illustrationKey: 'orthodontics',
    ),
    ClinicService(
      id: 'whitening',
      nameAr: 'استشارة تبييض الأسنان',
      nameEn: 'Teeth whitening consultation',
      descriptionAr: 'استفسر عن خيارات التبييض الملائمة بعد الفحص.',
      descriptionEn: 'Ask about whitening options suitable after an exam.',
      sortOrder: 9,
      categoryId: 'smile',
      categoryNameAr: 'تجميل الابتسامة',
      categoryNameEn: 'Smile design',
      illustrationKey: 'whitening',
    ),
    ClinicService(
      id: 'gum_care',
      nameAr: 'استشارة صحة اللثة',
      nameEn: 'Gum health consultation',
      descriptionAr: 'احجز تقييماً لصحة اللثة وخيارات العناية المتاحة.',
      descriptionEn: 'Request a gum health assessment and care discussion.',
      sortOrder: 10,
      categoryId: 'prevention',
      categoryNameAr: 'الفحص والوقاية',
      categoryNameEn: 'Check-ups and prevention',
      illustrationKey: 'gum_care',
    ),
  ];

  @override
  Future<ClinicProfile> getClinicProfile() async => const ClinicProfile(
    nameAr: 'عيادة د. مصطفى',
    nameEn: 'Dr Mustafa Dental Clinic',
    specialtyAr: 'طب الأسنان',
    specialtyEn: 'Dental care',
    taglineAr: 'احجز موعدك مع عيادة د. مصطفى.',
    taglineEn: 'Request an appointment with Dr Mustafa.',
  );

  @override
  Stream<List<ClinicService>> watchActiveServices() =>
      Stream<List<ClinicService>>.value(_services);

  @override
  Stream<List<ClinicGalleryItem>> watchGallery() =>
      Stream<List<ClinicGalleryItem>>.value(const []);

  @override
  Stream<List<ClinicAppointment>> watchAppointments(ClinicUser user) async* {
    yield _visibleAppointments(user);
    yield* _changes.stream.map((_) => _visibleAppointments(user));
  }

  List<ClinicAppointment> _visibleAppointments(ClinicUser user) {
    final result = user.isAdmin
        ? List<ClinicAppointment>.from(_appointments)
        : _appointments.where((item) => item.patientUid == user.uid).toList();
    result.sort((a, b) => a.preferredStart.compareTo(b.preferredStart));
    return result;
  }

  @override
  Future<void> createUserProfile({
    required String uid,
    required String email,
    required String displayName,
  }) async {}

  @override
  Future<void> requestAppointment({
    required ClinicUser user,
    required String serviceId,
    required DateTime preferredStart,
  }) async {
    _appointments.add(
      ClinicAppointment(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        patientUid: user.uid,
        patientName: user.displayName,
        patientEmail: user.email,
        serviceId: serviceId,
        preferredStart: preferredStart,
        status: AppointmentStatus.pending,
      ),
    );
    _changes.add(null);
  }

  @override
  Future<void> updateAppointmentStatus({
    required String appointmentId,
    required AppointmentStatus status,
  }) async {
    final index = _appointments.indexWhere((item) => item.id == appointmentId);
    if (index < 0) return;
    final current = _appointments[index];
    _appointments[index] = ClinicAppointment(
      id: current.id,
      patientUid: current.patientUid,
      patientName: current.patientName,
      patientEmail: current.patientEmail,
      serviceId: current.serviceId,
      preferredStart: current.preferredStart,
      status: status,
    );
    _changes.add(null);
  }

  @override
  Future<void> deleteUserData(String uid) async {
    _appointments.removeWhere((item) => item.patientUid == uid);
    _changes.add(null);
  }

  @override
  Future<bool> isClinicAdmin(String uid) async => uid == 'local-clinic-team';

  void dispose() => _changes.close();
}
