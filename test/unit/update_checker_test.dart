import 'package:flutter_test/flutter_test.dart';
import 'package:my_movie/core/utils/update_checker.dart';

void main() {
  test('isNewerVersion', () {
    expect(isNewerVersion('1.1.2', '1.1.1'), isTrue);
    expect(isNewerVersion('1.2.0', '1.1.9'), isTrue);
    expect(isNewerVersion('2.0', '1.9.9'), isTrue);
    expect(isNewerVersion('1.10.0', '1.9.0'), isTrue); // numeric, not text
    expect(isNewerVersion('1.1.1', '1.1.1'), isFalse);
    expect(isNewerVersion('1.1.0', '1.1.1'), isFalse);
    expect(isNewerVersion('1.1.1+5', '1.1.1'), isFalse); // build suffix ignored
    expect(isNewerVersion('', '1.1.1'), isFalse); // not set in Firebase
  });
}
