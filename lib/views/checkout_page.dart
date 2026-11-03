import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/services/order_service.dart';
import 'package:su35_ecommerce_app/views/order_success_page.dart';
import 'package:su35_ecommerce_app/views/payment_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  // name box starts with the logged-in user's name
  final nameController = TextEditingController(text: userName);
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  String payment = 'Cash on Delivery';
  bool isPlacing = false; // true while the order is being saved

  Future<void> submitOrder() async {
    String name = nameController.text.trim();
    String phone = phoneController.text.trim();
    String address = addressController.text.trim();

    // simple check: no empty boxes
    if (name.isEmpty || phone.isEmpty || address.isEmpty) {
      showMessage('Please fill in all fields');
      return;
    }
    if (cartItems.isEmpty) {
      showMessage('Your cart is empty');
      return;
    }

    setState(() {
      isPlacing = true;
    });
    try {
      // save to the database first (unpaid), for both COD and card
      final order = await placeOrder(
        name: name,
        phone: phone,
        address: address,
        paymentMethod: payment == 'Credit / Debit Card' ? 'card' : 'cod',
        cart: cartItems,
      );

      // only clear the cart AFTER the order is safely saved
      orders.insert(0, order);
      cartItems.clear();
      saveCartAndFavorites(); // the saved cart is empty too
      // the stock just went down: reload it in the background
      loadShopData().catchError((_) {});

      if (!mounted) return;
      // Card: go pay with Stripe. COD: done, show the success page.
      // pushReplacement so Back does not come back to checkout.
      Widget nextPage = OrderSuccessPage(order: order);
      if (order['payment'] == 'Credit / Debit Card') {
        nextPage = PaymentPage(order: order);
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => nextPage),
      );
    } catch (e) {
      // e.g. "Only 2 left of ASUS ROG ..." - nothing was saved, the cart stays
      showMessage(orderErrorMessage(e));
      // get the newest stock, so the cart and product pages show it
      try {
        await loadShopData();
      } catch (_) {
        // offline: the message above is enough
      }
      if (!mounted) return;
      setState(() {
        isPlacing = false;
      });
    }
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Checkout', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: EdgeInsets.all(15),
        children: [
          // ---------- SHIPPING INFO ----------
          buildTitle('Shipping Information'),
          TextField(
            controller: nameController,
            decoration: InputDecoration(
              labelText: 'Full Name',
              prefixIcon: Icon(Icons.person),
              border: OutlineInputBorder(),
            ),
          ),
          SizedBox(height: 15),
          TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: 'Phone Number',
              prefixIcon: Icon(Icons.phone),
              border: OutlineInputBorder(),
            ),
          ),
          SizedBox(height: 15),
          TextField(
            controller: addressController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: 'Address',
              prefixIcon: Icon(Icons.location_on),
              border: OutlineInputBorder(),
            ),
          ),

          SizedBox(height: 20),

          // ---------- PAYMENT ----------
          buildTitle('Payment Method'),
          buildPaymentOption('Cash on Delivery', Icons.payments),
          buildPaymentOption('Credit / Debit Card', Icons.credit_card),

          SizedBox(height: 20),

          // ---------- ORDER SUMMARY ----------
          buildTitle('Order Summary'),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Column(
              children: [
                for (var item in cartItems)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text('${item['product']['name']} x ${item['qty']}'),
                        ),
                        Text(formatPrice(item['product']['price'] * item['qty'])),
                      ],
                    ),
                  ),
                Divider(),
                Row(
                  children: [
                    Text('Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Spacer(),
                    Text(formatPrice(cartTotal()),
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),

      // ---------- PLACE ORDER BUTTON ----------
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(15),
        color: Colors.white,
        child: SafeArea(
          child: GestureDetector(
            // do nothing while saving, so the order is not placed twice
            onTap: isPlacing ? null : submitOrder,
            child: Container(
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(8),
              ),
              child: isPlacing
                  ? SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                    )
                  : Text(payment == 'Credit / Debit Card' ? 'Continue to Payment' : 'Place Order',
                      style: TextStyle(fontSize: 17, color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }

  // One payment choice. The selected one shows a filled red circle.
  Widget buildPaymentOption(String name, IconData icon) {
    bool selected = payment == name;
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: selected ? Colors.red : Colors.grey.shade300),
      ),
      child: ListTile(
        leading: Icon(icon),
        title: Text(name),
        trailing: Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
          color: selected ? Colors.red : Colors.grey,
        ),
        onTap: () {
          setState(() {
            payment = name;
          });
        },
      ),
    );
  }
}
