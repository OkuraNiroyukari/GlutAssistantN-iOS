import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:glutassistantn/pages/layout.dart';
import 'package:home_widget/home_widget.dart';

import '../config.dart';
import '../data.dart';
import '../type/course.dart';
import '../widget/lists.dart';
import 'log.dart';
import 'platform.dart';

@pragma("vm:entry-point")
void backgroundCallback(Uri? data) async {
  print("backgroundCallback: ${data?.host}");
  if (data?.host == "refresh") {
    backstageRefresh();
  }
}

Future<void> backstageRefresh() async {
  await runZoned(
    () async {
      print('backstageRefresh');
      await initHomeWidget();
      await reinitialize();
      await HomeWidgetUtils.updateWidgetContent();
      await Log.writeToFile();
    },
    zoneSpecification: new ZoneSpecification(print: (Zone self, ZoneDelegate parent, Zone zone, String line) {
      parent.print(zone, line);
      Log.record(line);
    }),
  );
}

List<List<String>> _customParser(List<Course> originalData, [bool isTodaySchedule = true]) {
  print('_customParser');
  List<List<String>> processedData = [];

  for (int i = 0; i < originalData.length; i++) {
    Course course = originalData[i];
    if (!isTodaySchedule) {

      processedData.add([
        course.name,
        course.location,
        course.index.toString(),
      ]);
      continue;
    }
    List status = timeUntilNextClass(course.index);
    if (status.last == "after") {
      if (i < originalData.length - 1 && i % 2 == 0) {
        Course nextCourse = originalData[i + 1];
        List lastStatus = timeUntilNextClass(nextCourse.index);
        if (nextCourse.name == course.name &&
            nextCourse.teacher == course.teacher &&
            nextCourse.location == course.location &&
            (lastStatus.last == "before" || lastStatus[2] > 0)) {

          processedData.add([
            course.name,
            course.location,
            course.index.toString(),
          ]);
          processedData.add([
            nextCourse.name,
            nextCourse.location,
            nextCourse.index.toString(),
          ]);
          i++;
          continue;
        }
      }
      if (status.last != "before" && status[2] > 0) {
        processedData.add([
          course.name,
          course.location,
          course.index.toString(),
        ]);
      }
    } else {
      processedData.add([
        course.name,
        course.location,
        course.index.toString(),
      ]);
    }
  }
  print("preSendData: $processedData");
  print('_customParser End');

  return processedData;
}

/// iOS widgets read from an App Group container; both the app and the
/// WidgetKit extension declare `group.com.nano71.glutassistantn`.
Future<void> initHomeWidget() async {
  if (!isIOS) return;
  try {
    await HomeWidget.setAppGroupId(AppConfig.appGroupId);
  } catch (e) {
    // A build without the App Group capability still has to run normally.
    print('initHomeWidget failed: $e');
  }
}

class HomeWidgetUtils {
  static const String nullSymbol = '{"value":[]}';
  static const platform = MethodChannel("com.nano71.glutassistantn/widget_check");

  static Future<bool> isWidgetAdded() async {
    try {
      final bool result = await platform.invokeMethod('isWidgetAdded');
      return result;
    } on PlatformException catch (e) {
      print("Failed to check widget status: '${e.message}'.");
      return false;
    }
  }

  static Future<void> updateWidgetContent() async {
    print('HomeWidgetUtils.updateWidgetContent');
    // if (!AppData.isLoggedIn) {
    //   print('Appwidget.updateWidgetContent.!isLoggedIn');
    //   commitUpdateWidgetTask(title: AppConfig.appTitle, message: AppConfig.notLoginError);
    //   return;
    // }

    List<Course> deepCopy(List<Course> list) {
      return List.from(list);
    }
    deepCopy(AppData.todaySchedule);
    String title = "今天的课表";
    List<List> originalData = _customParser(deepCopy(AppData.todaySchedule));
    if (originalData.isEmpty) {
      title = "明天的课表";
      originalData = _customParser(deepCopy(AppData.tomorrowSchedule), false);
      if (originalData.isEmpty) {
        print('HomeWidgetUtils.updateWidgetContent.originalData.isEmpty');
        await removeSchedules();
        await commitUpdateWidgetTask(title: AppConfig.appTitle, message: "真没课啦~");
        return;
      }
      await updateTomorrowSchedule(originalData);
    } else {
      await updateTodaySchedule(originalData);
    }
    await commitUpdateWidgetTask(title: title);
  }

  static Future<void> commitUpdateWidgetTask({String title = "", String message = ""}) async {
    print('HomeWidgetUtils.commitUpdateWidgetTask');
    try {
      await HomeWidget.saveWidgetData<String>("title", title);
      await HomeWidget.saveWidgetData<String>("message", message);
      await HomeWidget.updateWidget(
        name: AppConfig.widgetKind,
        iOSName: AppConfig.widgetKind,
        qualifiedAndroidName: 'com.nano71.glutassistantn.HomeWidgetProvider',
      );
    } catch (e) {
      print('commitUpdateWidgetTask failed: $e');
    }
  }

  static Future<void> updateTodaySchedule(List<List> originalData) async {
    print('HomeWidgetUtils.updateTodaySchedule');
    await updateTemplateOfList("todaySchedule", originalData);
  }

  static Future<void> updateTomorrowSchedule(List<List> originalData) async {
    print('HomeWidgetUtils.updateTomorrowSchedule');
    await updateTemplateOfList("tomorrowSchedule", originalData);
  }

  static Future<void> updateTemplateOfList(String id, List<List> list) async {
    await removeSchedules();

    try {
      await HomeWidget.saveWidgetData<String>(id, '{"value":' + jsonEncode(list) + "}");
    } catch (e) {
      print('updateTemplateOfList failed: $e');
    }
  }

  static Future<void> removeSchedules() async {
    try {
      await HomeWidget.saveWidgetData<String>("todaySchedule", nullSymbol);
      await HomeWidget.saveWidgetData<String>("tomorrowSchedule", nullSymbol);
      await HomeWidget.saveWidgetData<String>("message", "");
    } catch (e) {
      print('removeSchedules failed: $e');
    }
  }
}
