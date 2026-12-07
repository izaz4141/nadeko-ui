import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nadeko_ui/nadeko_ui.dart';

void main() {
  test('getColorSchemes returns matching light and dark schemes', () {
    final schemes = AppTheme.getColorSchemes(
      null,
      null,
      customSeed: Colors.pink,
      useDynamicColor: false,
    );

    expect(schemes.light.brightness, Brightness.light);
    expect(schemes.dark.brightness, Brightness.dark);
  });

  test('spacing constants stay in ascending order', () {
    expect(AppTheme.spaceXS, lessThan(AppTheme.spaceSM));
    expect(AppTheme.spaceSM, lessThan(AppTheme.spaceMD));
    expect(AppTheme.spaceMD, lessThan(AppTheme.spaceLG));
    expect(AppTheme.spaceLG, lessThan(AppTheme.spaceXL));
    expect(AppTheme.spaceXL, lessThan(AppTheme.spaceXXL));
  });
}
