import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebViewPrivacyPolicy extends StatefulWidget {
  const WebViewPrivacyPolicy({super.key});

  @override
  _WebViewPrivacyPolicyState createState() => _WebViewPrivacyPolicyState();
}

class _WebViewPrivacyPolicyState extends State<WebViewPrivacyPolicy> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
  _controller = WebViewController()
  ..setJavaScriptMode(JavaScriptMode.unrestricted)
  ..setNavigationDelegate(
    NavigationDelegate(
      onPageFinished: (url) {
        _controller.runJavaScript(
          "document.body.style.fontSize = '12px';"
        );
        setState(() {
          //_isLoading = false;
        });
      },
    ),
  )
  ..loadRequest(Uri.parse('https://quicoo.com/privacy-policy'));
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 400,
      child: WebViewWidget(controller: _controller));
  }
}
