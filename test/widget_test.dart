import 'package:flutter_test/flutter_test.dart';
import 'package:dr_mustafa/app.dart';
import 'package:dr_mustafa/data/auth_controller.dart';
import 'package:dr_mustafa/data/demo_clinic_repository.dart';

void main() {
  testWidgets('demo app opens in Arabic and can switch languages', (
    tester,
  ) async {
    final repository = DemoClinicRepository();
    final auth = AuthController(demoMode: true, clinicRepository: repository);
    addTearDown(auth.dispose);
    addTearDown(repository.dispose);

    await tester.pumpWidget(
      DrMustafaApp(auth: auth, clinicRepository: repository, demoMode: true),
    );
    await tester.pumpAndSettle();

    expect(find.text('د. مصطفى'), findsOneWidget);
    expect(find.text('اطلب موعداً'), findsOneWidget);
    expect(find.textContaining('نسخة تجريبية'), findsOneWidget);

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(find.text('Care for your smile starts here'), findsOneWidget);
    expect(
      find.text('Demo build — no information is sent to Firebase'),
      findsOneWidget,
    );
  });
}
