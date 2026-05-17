import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

class HomeWidgetService {
  static const String widgetName = 'CustomHomeWidget';
  static const String dataKey = 'weather_info';

  /// Updates the home widget with new weather information.
  static Future<void> updateWeatherWidget(String weatherDescription) async {
    try {
      await HomeWidget.saveWidgetData<String>(dataKey, weatherDescription);
      await HomeWidget.updateWidget(
        name: widgetName,
        androidName: widgetName,
      );
    } catch (e) {
      // In a real app, we might want to log this to a service like Crashlytics
      debugPrint('Error updating Home Widget: $e');
    }
  }
}
