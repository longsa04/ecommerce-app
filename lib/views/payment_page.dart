import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/services/payment_service.dart';
import 'package:su35_ecommerce_app/views/main_page.dart';
import 'package:su35_ecommerce_app/views/order_success_page.dart';
import 'package:su35_ecommerce_app/views/stripe_checkout_page.dart';
import 'package:url_launcher/url_launcher.dart';

// Pays one order by card with Stripe.
//
// 1. Asks the server for a Stripe payment page.
// 2. Shows it inside the app (StripeCheckoutPage). It closes by itself
//    when the customer pays or cancels.
// 3. Asks the server if the order is paid (the server asks Stripe).
//    Paid -> Order Success page. Not paid -> "Payment not successful".
class PaymentPage extends StatefulWidget {
  final dynamic order;

  const PaymentPage({super.key, required this.order});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  bool isWorking = true; // true while we wait for Stripe or the server
  bool failed = false; // true when the payment did not go through
  String message = '';

  @override
  void initState() {
    super.initState();
    pay();
  }

  Future<void> pay() async {
    setState(() {
      isWorking = true;
      failed = false;
      message = 'Opening the secure Stripe payment page...';
    });
    try {
      String? url = await createPaymentPage(widget.order['dbId']);
      if (!mounted) return;
      if (url != null) {
        if (kIsWeb) {
          // In a browser there is no WebView: open Stripe in a new tab.
          await launchUrl(Uri.parse(url));
          setState(() {
            isWorking = false;
            message = 'Finish paying in the new tab, then tap Check payment.';
          });
          return;
        }
        // Phone: wait here until the Stripe screen closes itself.
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => StripeCheckoutPage(url: url)),
        );
      }
      await verify();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isWorking = false;
        failed = true;
        message = paymentErrorMessage(e);
      });
    }
  }

  Future<void> verify() async {
    setState(() {
      isWorking = true;
      message = 'Checking your payment...';
    });
    try {
      String status = await checkPayment(widget.order['dbId']);
      if (status == 'paid') {
        goToSuccess();
        return;
      }
      message =
          'No money was taken.\nYou can try again, or pay later from My Orders.';
    } catch (e) {
      message = paymentErrorMessage(e);
    }
    if (!mounted) return;
    setState(() {
      isWorking = false;
      failed = true;
    });
  }

  void goToSuccess() {
    if (!mounted) return;
    // same map as in the orders list, so My Orders shows it too
    widget.order['paymentStatus'] = 'paid';
    if (widget.order['status'] == 'pending') {
      widget.order['status'] = 'processing';
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => OrderSuccessPage(order: widget.order),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Card Payment',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      // Center: keeps everything in the middle even when the buttons are hidden
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                failed ? Icons.cancel : Icons.credit_card,
                size: 100,
                color: failed ? Colors.red : Colors.grey.shade700,
              ),
              SizedBox(height: 15),
              Text(
                failed
                    ? 'Payment Not Successful'
                    : 'Order ${widget.order['id']}',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 5),
              Text(
                formatPrice(widget.order['total']),
                style: TextStyle(
                  fontSize: 20,
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 25),
              if (isWorking) ...[
                CircularProgressIndicator(),
                SizedBox(height: 15),
              ],
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade700),
              ),
              SizedBox(height: 30),

              // ---------- BUTTONS (hidden while working) ----------
              if (!isWorking) ...[
                buildButton('Try again', Colors.red, pay),
                SizedBox(height: 10),
                buildButton('Check payment', Colors.grey.shade700, verify),
                SizedBox(height: 10),
                TextButton(
                  onPressed: () {
                    // the order is saved as unpaid; it can be paid from My Orders
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => MainPage()),
                      (route) => false,
                    );
                  },
                  child: Text(
                    'Pay later',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget buildButton(String text, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 16,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
