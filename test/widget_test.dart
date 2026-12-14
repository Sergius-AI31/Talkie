import 'package:flutter_test/flutter_test.dart';
import 'package:talkie/main.dart';

void main() {
  testWidgets('Talkie inicia correctamente', (tester) async {
    await tester.pumpWidget(const TalkieApp());

    expect(find.text('talkie.'), findsOneWidget);

    expect(find.text('Simular acceso con Google'), findsOneWidget);

    await tester.tap(find.text('Simular acceso con Google'));

    await tester.pumpAndSettle();

    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Carlos'), findsOneWidget);
  });
}
