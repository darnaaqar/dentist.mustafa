import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/clinic_models.dart';
import 'clinic_repository.dart';

class FirestoreClinicRepository implements ClinicRepository {
  FirestoreClinicRepository(this._firestore, {this.isReadOnly = false});

  static const clinicId = 'dr_mustafa';

  final FirebaseFirestore _firestore;

  @override
  final bool isReadOnly;

  DocumentReference<Map<String, dynamic>> get _clinic =>
      _firestore.collection('clinics').doc(clinicId);

  CollectionReference<Map<String, dynamic>> get _appointments =>
      _clinic.collection('appointments');

  @override
  Future<ClinicProfile> getClinicProfile() async {
    final snapshot = await _clinic.get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) {
      return const ClinicProfile(
        nameAr: 'عيادة د. مصطفى',
        nameEn: 'Dr Mustafa Dental Clinic',
        specialtyAr: 'طب الأسنان',
        specialtyEn: 'Dental care',
        taglineAr: '',
        taglineEn: '',
      );
    }
    return ClinicProfile.fromMap(data);
  }

  @override
  Stream<List<ClinicService>> watchActiveServices() {
    return _clinic
        .collection('services')
        .where('active', isEqualTo: true)
        .orderBy('sortOrder')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ClinicService.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  @override
  Stream<List<ClinicGalleryItem>> watchGallery() {
    return _clinic
        .collection('gallery')
        .where('active', isEqualTo: true)
        .where('imageApproved', isEqualTo: true)
        .where('category', whereIn: const ['clinic', 'service'])
        .orderBy('sortOrder')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ClinicGalleryItem.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  @override
  Stream<List<ClinicAppointment>> watchAppointments(ClinicUser user) {
    final query = user.isAdmin
        ? _appointments
              .where('status', isEqualTo: 'pending')
              .orderBy('preferredStart')
        : _appointments
              .where('patientUid', isEqualTo: user.uid)
              .orderBy('preferredStart', descending: true);
    return query.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => _appointmentFromMap(doc.id, doc.data()))
          .toList(),
    );
  }

  @override
  Future<Set<String>> getFavoriteServiceIds(String uid) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .get();
    return snapshot.docs.map((document) => document.id).toSet();
  }

  @override
  Future<void> addFavoriteService(String uid, String serviceId) async {
    final favorite = _firestore
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(serviceId);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(favorite);
      if (snapshot.exists) return;
      transaction.set(favorite, {
        'serviceId': serviceId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<void> removeFavoriteService(String uid, String serviceId) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(serviceId)
        .delete();
  }

  @override
  Future<void> createUserProfile({
    required String uid,
    required String email,
    required String displayName,
  }) async {
    if (isReadOnly) {
      throw StateError('Account changes are disabled in read-only mode.');
    }
    await _firestore.collection('users').doc(uid).set({
      'email': email.trim().toLowerCase(),
      'displayName': displayName.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> requestAppointment({
    required ClinicUser user,
    required String serviceId,
    required DateTime preferredStart,
  }) async {
    if (isReadOnly) {
      throw StateError('Appointment requests are disabled in read-only mode.');
    }
    final profile = await _firestore.collection('users').doc(user.uid).get();
    final profileData = profile.data();
    if (profileData == null ||
        profileData['displayName'] is! String ||
        profileData['email'] is! String) {
      throw StateError('Patient profile is unavailable.');
    }
    await _appointments.add({
      'patientUid': user.uid,
      'patientName': profileData['displayName'],
      'patientEmail': profileData['email'],
      'serviceId': serviceId,
      'preferredStart': Timestamp.fromDate(preferredStart),
      'status': AppointmentStatus.pending.name,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> updateAppointmentStatus({
    required String appointmentId,
    required AppointmentStatus status,
  }) async {
    if (isReadOnly) {
      throw StateError('Appointment changes are disabled in read-only mode.');
    }
    await _appointments.doc(appointmentId).update({
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteUserData(String uid) async {
    if (isReadOnly) {
      throw StateError('Account changes are disabled in read-only mode.');
    }
    final profileRef = _firestore.collection('users').doc(uid);
    while (true) {
      final page = await _appointments
          .where('patientUid', isEqualTo: uid)
          .limit(300)
          .get();
      if (page.docs.isEmpty) break;

      final batch = _firestore.batch();
      for (final document in page.docs) {
        batch.delete(document.reference);
      }
      await batch.commit();
    }
    await profileRef.delete();
  }

  @override
  Future<bool> isClinicAdmin(String uid) async {
    if (isReadOnly) return false;
    final snapshot = await _clinic.collection('admins').doc(uid).get();
    return snapshot.data()?['enabled'] == true;
  }

  ClinicAppointment _appointmentFromMap(String id, Map<String, dynamic> data) {
    final preferredStart = data['preferredStart'];
    if (preferredStart is! Timestamp) {
      throw const FormatException('Appointment time is invalid.');
    }
    return ClinicAppointment(
      id: id,
      patientUid: data['patientUid'] as String? ?? '',
      patientName: data['patientName'] as String?,
      patientEmail: data['patientEmail'] as String?,
      serviceId: data['serviceId'] as String? ?? '',
      preferredStart: preferredStart.toDate(),
      status: AppointmentStatus.values.firstWhere(
        (status) => status.name == data['status'],
        orElse: () => AppointmentStatus.pending,
      ),
    );
  }
}
