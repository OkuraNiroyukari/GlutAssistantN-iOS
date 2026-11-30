import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';

import '../common/io.dart';
import '../config.dart';
import '../data.dart';
import '../pages/layout.dart';

Future<void> showThemeModeSheet(BuildContext context) async {
  final selected = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: readCardBackgroundColor(),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: readLineColor(),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "深色模式",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: readTextColor()),
              ),
              const SizedBox(height: 4),
              Text(
                "选择 App 的明暗外观",
                style: TextStyle(fontSize: 13, color: readTextColor2()),
              ),
              const SizedBox(height: 8),
              _ThemeModeTile(
                value: "system",
                icon: Remix.smartphone_line,
                title: "跟随系统",
                subtitle: "随 iPhone / iPad 的深色模式自动切换",
              ),
              _ThemeModeTile(
                value: "light",
                icon: Remix.sun_line,
                title: "浅色",
                subtitle: "始终使用浅色界面",
              ),
              _ThemeModeTile(
                value: "dark",
                icon: Remix.moon_line,
                title: "深色",
                subtitle: "始终使用深色界面",
              ),
            ],
          ),
        ),
      );
    },
  );

  if (selected == null || selected == AppData.themeMode) return;

  AppData.themeMode = selected;
  AppData.applyThemeMode();
  await writeConfig();
  eventBus.fire(UpdateAppThemeState());

  if (!context.mounted) return;
  // Rebuild the whole navigator so every page picks up the new text/card
  // colours, then return to "我的" where the switch was opened.
  Navigator.of(context).pushAndRemoveUntil(AppRouter(Layout()), (route) => false);
  Future.delayed(const Duration(milliseconds: 400), () {
    eventBus.fire(SetPageIndex(index: 2));
  });
}

class _ThemeModeTile extends StatelessWidget {
  final String value;
  final IconData icon;
  final String title;
  final String subtitle;

  const _ThemeModeTile({
    Key? key,
    required this.value,
    required this.icon,
    required this.title,
    required this.subtitle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final selected = AppData.themeMode == value;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => Navigator.of(context).pop(value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          children: [
            Icon(icon, color: selected ? readColor() : readTextColor2()),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      color: readTextColor(),
                      fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(fontSize: 12, color: readTextColor2())),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: selected ? readColor() : readArrowIconColor(),
            ),
          ],
        ),
      ),
    );
  }
}
