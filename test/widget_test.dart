import 'package:flutter_test/flutter_test.dart';
import 'package:hospital_staff_dashboard/main.dart';
import 'package:hospital_staff_dashboard/services/hospital_service.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Hospital app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => HospitalService()),
        ],
        child: const HospitalStaffApp(),
      ),
    );
    expect(find.byType(HospitalStaffApp), findsOneWidget);
  });
}
