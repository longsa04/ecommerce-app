import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';

// StatefulWidget because quantity and the heart can change.
class DetailPage extends StatefulWidget {
  final dynamic product;

  const DetailPage({super.key, required this.product});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  int qty = 1;

  @override
  Widget build(BuildContext context) {
    // In a State class, we get the product with "widget.product"
    final product = widget.product;
    final specs = product['specs'] as List;

    return Scaffold(
      appBar: AppBar(
        title: Text('${product['brand']}'),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                toggleFavorite(product);
              });
            },
            icon: Icon(
              isFavorite(product) ? Icons.favorite : Icons.favorite_border,
              color: isFavorite(product) ? Colors.red : Colors.black,
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          // ---------- IMAGE ----------
          Container(
            color: Colors.white,
            padding: EdgeInsets.all(20),
            child: Image.asset(
              '${product['image']}',
              height: 260,
              fit: BoxFit.contain,
            ),
          ),

          Padding(
            padding: EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ---------- NAME, CATEGORY, PRICE ----------
                Text('${product['name']}',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                SizedBox(height: 5),
                Text('${product['category']}',
                    style: TextStyle(fontSize: 15, color: Colors.grey)),
                SizedBox(height: 10),
                Text(formatPrice(product['price']),
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.red)),

                SizedBox(height: 20),

                // ---------- SPECS ----------
                Text('Specifications',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    children: [
                      // one Row for each spec in the list
                      for (var spec in specs)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Icon(Icons.check_circle, color: Colors.red, size: 18),
                              SizedBox(width: 8),
                              Expanded(child: Text('$spec', style: TextStyle(fontSize: 15))),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                // ---------- DESCRIPTION ----------
                Text('Description',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('${product['description']}',
                    style: TextStyle(fontSize: 15, color: Colors.grey.shade800, height: 1.4)),
              ],
            ),
          ),
        ],
      ),

      // ---------- BOTTOM BAR: QUANTITY + ADD TO CART ----------
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 6)],
        ),
        child: SafeArea(
          child: Row(
            children: [
              // minus button
              IconButton(
                onPressed: () {
                  if (qty > 1) {
                    setState(() {
                      qty--;
                    });
                  }
                },
                icon: Icon(Icons.remove_circle_outline),
              ),
              Text('$qty', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              // plus button
              IconButton(
                onPressed: () {
                  setState(() {
                    qty++;
                  });
                },
                icon: Icon(Icons.add_circle_outline),
              ),
              SizedBox(width: 10),
              // add to cart button
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    addToCart(product, qty);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Added $qty x ${product['name']} to cart'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                    setState(() {
                      qty = 1; // reset after adding
                    });
                  },
                  child: Container(
                    height: 50,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('Add to Cart',
                        style: TextStyle(fontSize: 17, color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
