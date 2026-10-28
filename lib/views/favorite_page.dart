import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/widgets/product_image.dart';
import 'package:su35_ecommerce_app/views/detail_page.dart';

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Favorites', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: favoriteItems.isEmpty ? buildEmptyFavorite() : buildFavoriteList(),
    );
  }

  // ---------- EMPTY FAVORITE ----------
  Widget buildEmptyFavorite() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite_border, size: 80, color: Colors.grey),
          SizedBox(height: 10),
          Text('No favorites yet', style: TextStyle(fontSize: 18, color: Colors.grey)),
          SizedBox(height: 5),
          Text('Tap the heart on a product to save it here',
              style: TextStyle(fontSize: 14, color: Colors.grey)),
        ],
      ),
    );
  }

  // ---------- LIST OF FAVORITES ----------
  Widget buildFavoriteList() {
    return ListView.builder(
      padding: EdgeInsets.all(10),
      itemCount: favoriteItems.length,
      itemBuilder: (context, index) {
        final product = favoriteItems[index];

        return GestureDetector(
          onTap: () {
            // open detail, then refresh this page when we come back
            Navigator.push(context,
                    MaterialPageRoute(builder: (context) => DetailPage(product: product)))
                .then((value) => setState(() {}));
          },
          child: Container(
            margin: EdgeInsets.only(bottom: 10),
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 4)],
            ),
            child: Row(
              children: [
                ProductImage('${product['image']}', width: 80, height: 80),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${product['name']}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      SizedBox(height: 4),
                      Text('${product['brand']}', style: TextStyle(color: Colors.grey.shade700)),
                      SizedBox(height: 4),
                      Text(formatPrice(product['price']),
                          style: TextStyle(fontSize: 15, color: Colors.red, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                // remove from favorite
                IconButton(
                  onPressed: () {
                    setState(() {
                      toggleFavorite(product);
                    });
                  },
                  icon: Icon(Icons.favorite, color: Colors.red),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
