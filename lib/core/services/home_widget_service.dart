import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

class HomeWidgetService {
  static const String widgetName = 'CustomHomeWidget';
  static const String dataKey = 'balance_summary';
  static const String whatsappKey = 'whatsapp_phone';

  static Future<void> updateWidget(String summary) async {
    try {
      await HomeWidget.saveWidgetData<String>(dataKey, summary);
      await HomeWidget.updateWidget(
        name: widgetName,
        androidName: widgetName,
      );
    } catch (e) {
      debugPrint('Error updating Home Widget: $e');
    }
  }

  static Future<void> setWhatsappPhone(String phone) async {
    try {
      await HomeWidget.saveWidgetData<String>(whatsappKey, phone);
      await HomeWidget.updateWidget(
        name: widgetName,
        androidName: widgetName,
      );
    } catch (e) {
      debugPrint('Error setting WhatsApp phone in Home Widget: $e');
    }
  }
}
