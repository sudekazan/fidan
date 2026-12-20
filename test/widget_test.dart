import 'package:fidan/core/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Uygulama açılır', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: FidanApp()));
    expect(find.byType(FidanApp), findsOneWidget);
  });
}
