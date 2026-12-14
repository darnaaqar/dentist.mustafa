import 'dart:async';

import '../domain/clinic_models.dart';
import 'clinic_repository.dart';

class DemoClinicRepository implements ClinicRepository {
  DemoClinicRepository();

  final List<ClinicAppointment> _appointments = [];
  final StreamController<void> _changes = StreamController<void>.broadcast();

  static const List<ClinicService> _services = [
    ClinicService(
      id: 'consultation',
      nameAr: 'فحص الأسنان',
      nameEn: 'Dental check-up',
      descriptionAr: 'طلب موعد للفحص الدوري والتقييم.',
      descriptionEn: 'Request a routine check-up appointment.',
      sortOrder: 1,
    ),
    ClinicService(
      id: 'cleaning',
      nameAr: 'تنظيف الأسنان',
      nameEn: 'Dental cleaning',
      descriptionAr: 'طلب موعد لخدمات تنظيف الأسنان.',
      descriptionEn: 'Request an appointment for a cleaning service.',
      sortOrder: 2,
    ),
    ClinicService(
      id: 'cosmetic',
      nameAr: 'استشارة تجميلية',
      nameEn: 'Cosmetic consultation',
      descriptionAr: 'تحدث مع العيادة عن خياراتك المتاحة.',
      descriptionEn: 'Ask the clinic about available options.',
      sortOrder: 3,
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
  Future<bool> isClinicAdmin(String uid) async => uid == 'demo-doctor';

  void dispose() => _changes.close();
}
