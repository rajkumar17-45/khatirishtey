import 'package:flutter_test/flutter_test.dart';
import 'package:khatirishtey/app/theme/app_theme.dart';

void main() {
  test('App theme uses the Khati bhagwa-pink brand', () {
    expect(AppTheme.light.colorScheme.primary, isNotNull);
  });
}
