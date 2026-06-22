import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // 验证测试框架能正常运行
    expect(1 + 1, equals(2));
  });
}
