import '../domain/clinic_models.dart';

abstract interface class ClinicRepository {
  bool get isReadOnly;

  Future<ClinicProfile> getClinicProfile();

  Stream<List<ClinicService>> watchActiveServices();

  Stream<List<ClinicGalleryItem>> watchGallery();

  Stream<List<ClinicAppointment>> watchAppointments(ClinicUser user);

  Future<Set<String>> getFavoriteServiceIds(String uid);

  Future<void> addFavoriteService(String uid, String serviceId);

  Future<void> removeFavoriteService(String uid, String serviceId);

  Future<void> createUserProfile({
    required String uid,
    required String email,
    required String displayName,
  });

  Future<void> requestAppointment({
    required ClinicUser user,
    required String serviceId,
    required DateTime preferredStart,
  });

  Future<void> updateAppointmentStatus({
    required String appointmentId,
    required AppointmentStatus status,
  });

  Future<void> deleteUserData(String uid);

  Future<bool> isClinicAdmin(String uid);
}
