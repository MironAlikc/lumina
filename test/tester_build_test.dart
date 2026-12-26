import 'package:flutter_test/flutter_test.dart';
import 'package:lumina/features/pro/data/pro_service.dart';

void main() {
  test('Pro is open only when the build asks for it', () async {
    expect(ProService.devUnlocked, ProService.isTesterBuild);
    expect(await ProService().isPro(), ProService.isTesterBuild);
  });
}
