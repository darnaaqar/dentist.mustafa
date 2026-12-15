import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/auth_controller.dart';
import 'data/clinic_repository.dart';
import 'data/demo_clinic_repository.dart';
import 'data/firestore_clinic_repository.dart';
import 'firebase_options.dart';

const bool _demoMode = bool.fromEnvironment('DEMO_MODE', defaultValue: true);
const bool _firebaseReadOnly = bool.fromEnvironment(
  'FIREBASE_READ_ONLY',
  defaultValue: false,
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final ClinicRepository clinicRepository;
  if (_demoMode) {
    clinicRepository = DemoClinicRepository();
  } else {
    await Firebase.initializeApp(options: FirebaseBuildOptions.android);
    clinicRepository = FirestoreClinicRepository(
      FirebaseFirestore.instance,
      isReadOnly: _firebaseReadOnly,
    );
  }

  final auth = AuthController(
    demoMode: _demoMode || _firebaseReadOnly,
    clinicRepository: clinicRepository,
  );

  runApp(DrMustafaApp(auth: auth, clinicRepository: clinicRepository));
}
