import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/widgets/product_image.dart';
import 'package:su35_ecommerce_app/views/detail_page.dart';

// One product card. We use it on the Home page AND the Product page,
// so we only need to write the design once.
class ProductCard extends StatelessWidget {
  final dynamic product;

  // A function given by the parent page.
  // We call it when something changes (heart / cart), so the parent can setState.
  final VoidCallback onChanged;

  const ProductCard({super.key, required this.product, required this.onChanged});

  bool get isSoldOut => (product['stock'] ?? 0) == 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Open detail page. When we come back, refresh the parent page.
        Navigator.push(context,
                MaterialPageRoute(builder: (context) => DetailPage(product: product)))
            .then((value) => onChanged());
      },
      child: Container(
        clipBehavior: Clip.hardEdge,
        margin: EdgeInsets.all(5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade300,
              blurRadius: 6,
              offset: Offset(0, 2),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------- IMAGE + HEART ----------
            Stack(
              children: [
                Container(
                  height: 130,
                  width: double.infinity,
                  color: Colors.white,
                  padding: EdgeInsets.all(8),
                  child: ProductImage('${product['image']}'),
                ),
                if (isSoldOut)
                  Positioned(
                    left: 8,
                    top: 8,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text('Out of stock',
                          style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: GestureDetector(
                    onTap: () {
                      toggleFavorite(product);
                      onChanged();
                    },
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.grey.shade200,
                      child: Icon(
                        isFavorite(product) ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite(product) ? Colors.red : Colors.black,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            Divider(height: 1, thickness: 1, color: Colors.grey.shade200),

            // ---------- TEXT + CART BUTTON ----------
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${product['name']}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '${product['brand']}',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                    ),
                    Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          formatPrice(product['price']),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            // no more left in stock for this customer
                            if (canStillAdd(product) <= 0) {
                              String text = isSoldOut
                                  ? 'Sorry, ${product['name']} is out of stock'
                                  : 'Only ${product['stock']} in stock, all already in your cart';
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(text), duration: Duration(seconds: 2)),
                              );
                              return;
                            }
                            addToCart(product, 1);
                            onChanged();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${product['name']} added to cart'),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: isSoldOut ? Colors.grey : Colors.red,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Icon(Icons.add_shopping_cart, color: Colors.white, size: 20),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
