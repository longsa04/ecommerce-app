import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/views/order_success_page.dart';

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

  void placeOrder() {
    String name = nameController.text;
    String phone = phoneController.text;
    String address = addressController.text;

    // simple check: no empty boxes
    if (name.isEmpty || phone.isEmpty || address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    DateTime now = DateTime.now();
    var order = {
      'id': 'SP${1001 + orders.length}',
      'date': '${now.day}/${now.month}/${now.year} ${now.hour}:${now.minute.toString().padLeft(2, '0')}',
      'items': List.from(cartItems), // copy, because we clear the cart below
      'total': cartTotal(),
      'name': name,
      'phone': phone,
      'address': address,
      'payment': payment,
    };

    orders.add(order);
    cartItems.clear();

    // replace checkout with the success page (so Back does not come back here)
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => OrderSuccessPage(order: order)),
    );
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
            onTap: placeOrder,
            child: Container(
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('Place Order',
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
