import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:addis_transit_helper/main.dart';

void main() {
  testWidgets('App loads home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: AddisTransitApp()));
    await tester.pump();

    expect(find.text('Addis Transit Helper'), findsOneWidget);
    expect(find.text('Routes'), findsOneWidget);
    expect(find.text('Plan Trip'), findsOneWidget);
  });
}
