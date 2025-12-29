import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // для SystemChrome
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'splash_screen.dart';
import 'services/apps_flyer_service.dart';

// Firebase
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Если Firebase уже запущен нативом — просто идем дальше, не крашим приложение
    print("Firebase уже инициализирован: $e");
  }
  print("🔔 Background message: ${message.messageId}");
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();


  // Инициализация Firebase
try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Если Firebase уже запущен нативом — просто идем дальше, не крашим приложение
    print("Firebase уже инициализирован: $e");
  }

  // Обработчик фоновых сообщений
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Запрашиваем разрешение на уведомления
  final messaging = FirebaseMessaging.instance;
  final settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );
  print("🔐 Notification permission: ${settings.authorizationStatus}");

  final appsFlyerService = AppsFlyerService();
  await appsFlyerService.init();

  // Получаем FCM токен
  final token = await messaging.getToken();
  print("📱 FCM TOKEN: $token");

  // Подписка на топик (если нужно)
  await messaging.subscribeToTopic("weather");

  // Включаем fullscreen immersive
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Dragon Money', 
      home: SplashScreen(),
    );
  }
}

class WebAppScreen extends StatefulWidget {
  const WebAppScreen({super.key});

  @override
  State<WebAppScreen> createState() => _WebAppScreenState();
}

class _WebAppScreenState extends State<WebAppScreen> {
  late final WebViewController controller;

  final List<String> externalDomains = [
    "vk.com",
    "x.com",
    "dragon-partners.com",
    "drgnshop.com",
  ];

  @override
  void initState() {
    super.initState();

    // Сообщения в форграунде
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("🔔 Foreground message: ${message.notification?.title}");
      print("   body: ${message.notification?.body}");
      print("   data: ${message.data}");
    });

    // Восстанавливаем immersive режим при открытии
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) {
            final url = request.url;

            if (url.startsWith("tg://")) {
              _openExternally(url);
              return NavigationDecision.prevent;
            }

            final uri = Uri.parse(url);
            final host = uri.host;

            for (var domain in externalDomains) {
              if (host.contains(domain)) {
                _openExternally(url);
                return NavigationDecision.prevent;
              }
            }

            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse("https://game-best-play.site/VNbcJW")); 
  }

  Future<void> _openExternally(String url) async {
    await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WillPopScope(
        onWillPop: () async {
          if (await controller.canGoBack()) {
            controller.goBack();
            return false;
          }
          return true;
        },
        child: SafeArea(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              // каждый тап — возвращаем immersive режим
              SystemChrome.setEnabledSystemUIMode(
                SystemUiMode.immersiveSticky,
              );
            },
            child: WebViewWidget(controller: controller),
          ),
        ),
      ),
    );
  }
}
