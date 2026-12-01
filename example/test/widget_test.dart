import 'package:flutter_boring_avatars/flutter_boring_avatars.dart';
import 'package:flutter_boring_avatars_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders animated avatars', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.byType(AnimatedBoringAvatar), findsWidgets);
  });
}
