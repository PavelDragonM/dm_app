import 'dart:async';
import 'package:appsflyer_sdk/appsflyer_sdk.dart';
import 'package:flutter/foundation.dart'; // Нужен для kDebugMode

class AppsFlyerService {
  // Поля для ключей
  final String _afDevKey = "UpwEgVJNxDpFuTSHsCwiYi"; // <--- ВСТАВИТЬ СЮДА
  final String _appId = ""; // <--- ID для iOS (если есть). Для Android оставьте любые цифры, он игнорируется.

  late AppsflyerSdk _appsflyerSdk;

  // Инициализация
  Future<void> init() async {
    final AppsFlyerOptions options = AppsFlyerOptions(
      afDevKey: _afDevKey,
      appId: _appId,
      showDebug: true, // В релизе логи будут отключены
      timeToWaitForATTUserAuthorization: 50, // Настройка для iOS 14+
      disableAdvertisingIdentifier: false, 
      disableCollectASA: false,
    );

    _appsflyerSdk = AppsflyerSdk(options);

    // Запуск SDK
    await _appsflyerSdk.initSdk(
      registerConversionDataCallback: true, // Получать данные о том, откуда пришел юзер
      registerOnAppOpenAttributionCallback: true, 
      registerOnDeepLinkingCallback: true, 
    ).then((result) {
      if (kDebugMode) {
        print("AppsFlyer init result: $result");
      }
    }).catchError((error) {
      if (kDebugMode) {
        print("AppsFlyer init error: $error");
      }
    });
  }

  // Метод для логирования событий (покупок, регистраций и т.д.)
  Future<bool?> logEvent(String eventName, Map<String, dynamic> eventValues) async {
    return _appsflyerSdk.logEvent(eventName, eventValues);
  }
}