import 'package:burrfy_kitchen/burrfy_kitchen_app.dart';
import 'package:burrfy_kitchen/core/utils/constants/app_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('BurrfyKitchenApp renders onboarding screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const BurrfyKitchenApp());
    await tester.pumpAndSettle();

    expect(find.text(AppText.onboardingTitle1), findsOneWidget);
    expect(find.text(AppText.skip), findsOneWidget);
  });
}
