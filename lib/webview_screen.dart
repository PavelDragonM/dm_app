import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class WebAppScreen extends StatefulWidget {
  const WebAppScreen({super.key});

  @override
  State<WebAppScreen> createState() => _WebAppScreenState();
}

class _WebAppScreenState extends State<WebAppScreen> {
  late final WebViewController controller;

  // Домены, которые открываем во внешнем приложении
  final List<String> externalDomains = [
    "vk.com",
    "x.com",
    "dragon-partners.com",
    "drgnshop.com",
  ];

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) {
            final url = request.url;

            // Telegram deep link
            if (url.startsWith("tg://")) {
              _openExternally(url);
              return NavigationDecision.prevent;
            }

            Uri uri = Uri.parse(url);
            String? host = uri.host;

            // открываем указанные домены во внешнем браузере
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
      ..loadRequest(Uri.parse("https://dgr.so/fee4ev1ng")); // твой URL
  }

  Future<void> _openExternally(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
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
          child: WebViewWidget(controller: controller),
        ),
      ),
    );
  }
}
