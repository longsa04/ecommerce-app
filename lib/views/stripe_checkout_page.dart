import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/services/payment_service.dart';
import 'package:webview_flutter/webview_flutter.dart';

// Shows the Stripe payment page INSIDE the app (a WebView, not Chrome).
//
// When the customer pays or presses Back on the Stripe page, Stripe sends
// them to our payment-done address. We catch that address, close this
// screen by ourselves, and PaymentPage then asks the server if it is paid.
class StripeCheckoutPage extends StatefulWidget {
  final String url;

  const StripeCheckoutPage({super.key, required this.url});

  @override
  State<StripeCheckoutPage> createState() => _StripeCheckoutPageState();
}

class _StripeCheckoutPageState extends State<StripeCheckoutPage> {
  late final WebViewController controller;
  bool isLoading = true;
  bool isClosed = false; // so we never close the screen twice

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted) // Stripe needs JavaScript
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            if (isFinished(request.url)) return NavigationDecision.prevent;
            return NavigationDecision.navigate;
          },
          // backup: some redirects only show up here
          onPageStarted: isFinished,
          onPageFinished: (url) {
            if (!mounted) return;
            setState(() {
              isLoading = false;
            });
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  // Is Stripe sending us to the "done" address? Then close this screen.
  bool isFinished(String url) {
    if (!url.startsWith(paymentDoneUrl)) return false;
    if (!isClosed && mounted) {
      isClosed = true;
      Navigator.pop(context);
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Secure Payment', style: TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: Icon(Icons.close),
          onPressed: () => Navigator.pop(context), // PaymentPage checks the result
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: controller),
          if (isLoading) Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
