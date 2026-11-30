import 'dart:io';

import 'package:flutter/foundation.dart';

/// Platform helpers kept in one place so the shared Dart code stays readable.
///
/// The iOS build only supports iOS 15+, so `dart:io` is always available on
/// the platforms this app targets. The `kIsWeb` guards simply keep the helpers
/// safe if the project is ever compiled for web.
bool get isAndroid => !kIsWeb && Platform.isAndroid;

bool get isIOS => !kIsWeb && Platform.isIOS;

bool get isMobile => isAndroid || isIOS;
