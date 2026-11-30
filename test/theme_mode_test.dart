import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glutassistantn/data.dart';

void main() {
  test('theme mode resolves light, dark and system correctly', () {
    AppData.themeMode = "light";
    AppData.applyThemeMode(Brightness.dark);
    expect(AppData.isDarkTheme, isFalse);
    expect(AppData.themeModeLabel, "浅色");

    AppData.themeMode = "dark";
    AppData.applyThemeMode(Brightness.light);
    expect(AppData.isDarkTheme, isTrue);
    expect(AppData.themeModeLabel, "深色");

    AppData.themeMode = "system";
    AppData.applyThemeMode(Brightness.dark);
    expect(AppData.isDarkTheme, isTrue);
    AppData.applyThemeMode(Brightness.light);
    expect(AppData.isDarkTheme, isFalse);
    expect(AppData.themeModeLabel, "跟随系统");
  });
}
