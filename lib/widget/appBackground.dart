import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../data.dart';

/// Root wallpaper layer. It sits behind the Navigator, so every transparent
/// Scaffold shows the user's photo while cards and navigation stay readable.
class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!AppData.hasCustomBackground) return child;

    final opacity = AppData.backgroundOpacity.clamp(0.0, 1.0).toDouble();
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: readBackgroundColor()),
        Image.file(
          File(AppData.backgroundImagePath),
          fit: BoxFit.cover,
          opacity: AlwaysStoppedAnimation(opacity),
          gaplessPlayback: true,
          errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
        ),
        child,
      ],
    );
  }
}
