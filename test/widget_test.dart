import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dr_mustafa/app.dart';
import 'package:dr_mustafa/data/auth_controller.dart';
import 'package:dr_mustafa/data/demo_clinic_repository.dart';
import 'package:dr_mustafa/features/shared/dental_illustrations.dart';

void main() {
  testWidgets('clinic app hides build-mode labels and switches languages', (
    tester,
  ) async {
    final repository = DemoClinicRepository();
    final auth = AuthController(demoMode: true, clinicRepository: repository);
    addTearDown(auth.dispose);
    addTearDown(repository.dispose);

    await tester.pumpWidget(
      DrMustafaApp(auth: auth, clinicRepository: repository),
    );
    await tester.pumpAndSettle();

    expect(find.text('د. مصطفى'), findsOneWidget);
    expect(find.text('اطلب موعداً'), findsOneWidget);
    expect(find.textContaining('Demo'), findsNothing);

    await tester.tap(find.text('اطلب موعداً'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تسجيل الدخول أو إنشاء حساب'));
    await tester.pumpAndSettle();
    expect(find.text('متابعة كمراجع'), findsOneWidget);
    expect(find.textContaining('Demo'), findsNothing);
    Navigator.of(tester.element(find.text('اختر طريقة المتابعة'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    expect(find.text('Care for your smile starts here'), findsOneWidget);
    expect(find.textContaining('Demo'), findsNothing);

    await tester.tap(find.text('Services'));
    await tester.pumpAndSettle();
    expect(find.byType(DentalArchArtwork), findsOneWidget);
    expect(find.text('Check-ups and prevention'), findsWidgets);
    expect(find.byType(DentalServiceIcon), findsWidgets);
    final catalog = await repository.watchActiveServices().first;
    expect(catalog, hasLength(10));
    expect(catalog.any((service) => service.id == 'orthodontics'), isTrue);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Privacy and data'));
    await tester.pumpAndSettle();
    expect(find.textContaining('stay in the app memory'), findsOneWidget);
  });
}
