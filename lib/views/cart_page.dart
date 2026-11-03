import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/widgets/product_image.dart';
import 'package:su35_ecommerce_app/views/checkout_page.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Cart', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      // if the cart is empty show a message, else show the list
      body: cartItems.isEmpty ? buildEmptyCart() : buildCartList(),
      bottomNavigationBar: cartItems.isEmpty ? null : buildCheckoutBar(),
    );
  }

  // ---------- EMPTY CART ----------
  Widget buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey),
          SizedBox(height: 10),
          Text(
            'Your cart is empty',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // ---------- LIST OF CART ITEMS ----------
  Widget buildCartList() {
    return ListView.builder(
      padding: EdgeInsets.all(10),
      itemCount: cartItems.length,
      itemBuilder: (context, index) {
        final item = cartItems[index];
        final product = item['product'];

        return Container(
          margin: EdgeInsets.only(bottom: 10),
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 4)],
          ),
          child: Row(
            children: [
              // image
              ProductImage('${product['image']}', width: 80, height: 80),
              SizedBox(width: 10),

              // name + price + qty buttons
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${product['name']}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      formatPrice(product['price']),
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            setState(() {
                              if (item['qty'] > 1) {
                                item['qty']--;
                              } else {
                                cartItems.removeAt(index); // qty 1 -> remove
                              }
                            });
                            saveCartAndFavorites();
                          },
                          icon: Icon(Icons.remove_circle_outline),
                        ),
                        Text(
                          '${item['qty']}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            // not more than the stock
                            if (canStillAdd(product) <= 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Only ${product['stock']} in stock'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                              return;
                            }
                            setState(() {
                              item['qty']++;
                            });
                            saveCartAndFavorites();
                          },
                          icon: Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                    // stock went down after this was added (another customer bought it)
                    if (item['qty'] > (product['stock'] ?? 0))
                      Text(
                        (product['stock'] ?? 0) == 0
                            ? 'Out of stock - please remove'
                            : 'Only ${product['stock']} left - please lower the quantity',
                        style: TextStyle(fontSize: 12, color: Colors.orange.shade800),
                      ),
                  ],
                ),
              ),

              // delete button
              IconButton(
                onPressed: () {
                  setState(() {
                    cartItems.removeAt(index);
                  });
                  saveCartAndFavorites();
                },
                icon: Icon(Icons.delete_outline, color: Colors.red),
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------- TOTAL + CHECKOUT BUTTON ----------
  Widget buildCheckoutBar() {
    return Container(
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 6)],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total (${cartCount()} items)',
                  style: TextStyle(color: Colors.grey),
                ),
                Text(
                  formatPrice(cartTotal()),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            Spacer(),
            GestureDetector(
              onTap: () {
                // open checkout, refresh the cart when we come back
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => CheckoutPage()),
                ).then((value) => setState(() {}));
              },
              child: Container(
                height: 50,
                padding: EdgeInsets.symmetric(horizontal: 30),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Checkout',
                  style: TextStyle(
                    fontSize: 17,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
