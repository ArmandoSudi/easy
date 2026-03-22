import 'package:easy/src/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows auth screen on app start', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: EasyExetatApp()));

    await tester.pumpAndSettle();

    expect(find.text('Bienvenue sur Easy Exetat'), findsOneWidget);
  });
}
