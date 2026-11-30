import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:glutassistantn/common/log.dart';
import 'package:glutassistantn/pages/layout.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:workmanager/workmanager.dart';

import 'common/homeWidget.dart';
import 'common/io.dart';
import 'common/noRipple.dart';
import 'common/service.dart';
import 'widget/appBackground.dart';
import 'config.dart';
import 'data.dart';

void main() async {
  Future<void> run() async {
    WidgetsFlutterBinding.ensureInitialized();
    Workmanager().initialize(callbackDispatcher);
    await initHomeWidget();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(statusBarColor: Colors.transparent));
    if (!AppData.isReleaseMode) {
      // Optional dev shortcut: pass a JSON config with
      // --dart-define=DEV_CONFIG='{"studentId":"...","password":"..."}'.
      // Never commit real credentials to the repository.
      const devConfig = String.fromEnvironment('DEV_CONFIG');
      if (devConfig.isNotEmpty) {
        await writeConfig2(devConfig);
      }
    }

    print("start...");
    await readConfig();
    await readDeviceInfo();
    AppData.applyThemeMode();
    AppData.isLoggedIn = AppData.studentId != "";
    runApp(App());
  }

  if (AppData.isReleaseMode)
    runZoned(() {
      SentryFlutter.init((options) {
        const sentryDsn = String.fromEnvironment('SENTRY_DSN');
        if (sentryDsn.isNotEmpty) options.dsn = sentryDsn;
        options.tracesSampleRate = 1.0;
        // ignore: experimental_member_use
        options.profilesSampleRate = 1.0;
        options.replay.onErrorSampleRate = 1.0;
        options.replay.sessionSampleRate = 1.0;
        options.beforeSend = (SentryEvent event, Hint? hint) {
          final isRealError = event.throwable != null || (event.exceptions?.isNotEmpty ?? false);
          if (isRealError) {
            final errorMessage = event.throwable.toString();
            print("意外错误: $errorMessage");
            eventBus.fire(ErrorEvent("意外错误"));
          }
          return event;
        };
      }, appRunner: run);
    }, zoneSpecification: new ZoneSpecification(print: (Zone self, ZoneDelegate parent, Zone zone, String line) {
      parent.print(zone, line);
      Log.record(line);
    }));
  else {
    run();
  }
}

class App extends StatefulWidget {
  App({Key? key}) : super(key: key);

  static void refreshApp(BuildContext context) {
    context.findAncestorStateOfType<_AppState>()?.restartApp();
  }

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> with WidgetsBindingObserver {
  Key appKey = UniqueKey();
  late StreamSubscription<UpdateAppThemeState> eventBusListener;
  late StreamSubscription<UpdateBackgroundState> backgroundListener;
  Color labelTextColor = readTextColor();
  Color selectedLabelTextColor = readColor();
  PageTransitionsBuilder pageTransitionsBuilder() =>
      FadeForwardsPageTransitionsBuilder(backgroundColor: readBackgroundColor());

  void restartApp() {
    setState(() {
      appKey = UniqueKey(); // 重新生成 Key，触发整个应用重建
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AppData.applyThemeMode();
    setSystemNavigationBarColor(readBackgroundColor());

    backgroundListener = eventBus.on<UpdateBackgroundState>().listen((event) {
      if (mounted) setState(() {});
    });

    eventBusListener = eventBus.on<UpdateAppThemeState>().listen((event) {
      print("更换主题");
      setSystemNavigationBarColor(readCardBackgroundColor());
      setState(() {
        labelTextColor = readTextColor();
        selectedLabelTextColor = readColor();
      });
    });
  }

  @override
  void didChangePlatformBrightness() {
    if (AppData.themeMode != "system") return;
    AppData.applyThemeMode(WidgetsBinding.instance.platformDispatcher.platformBrightness);
    setSystemNavigationBarColor(readCardBackgroundColor());
    setState(() {
      labelTextColor = readTextColor();
      selectedLabelTextColor = readColor();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        key: appKey,
        builder: (context, child) => AppBackground(child: child ?? const SizedBox.shrink()),
        scaffoldMessengerKey: scaffoldMessengerKey,
        debugShowCheckedModeBanner: false,
        navigatorObservers: [PageStackObserver()],
        scrollBehavior: NoGlowScrollBehavior(),
        theme: ThemeData(
          brightness: AppData.isDarkTheme ? Brightness.dark : Brightness.light,
          useMaterial3: false,
          pageTransitionsTheme: PageTransitionsTheme(
            builders: {
              TargetPlatform.android:
                  canEnableOnBackInvokedCallback() ? PredictiveBackPageTransitionsBuilder() : pageTransitionsBuilder(),
              TargetPlatform.iOS: cupertino.CupertinoPageTransitionsBuilder(),
            },
          ),
          navigationBarTheme: NavigationBarThemeData(
            labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
              (states) {
                if (states.contains(WidgetState.selected)) {
                  return TextStyle(color: selectedLabelTextColor);
                }
                return TextStyle(color: labelTextColor);
              },
            ),
          ),
        ),
        title: AppConfig.appTitle,
        home: DataPreloadPage());
  }

  @override
  void dispose() {
    // TODO: implement dispose
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
    eventBusListener.cancel();
    backgroundListener.cancel();
  }
}
