import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/views/cart_page.dart';
import 'package:su35_ecommerce_app/views/favorite_page.dart';
import 'package:su35_ecommerce_app/views/home_page.dart';
import 'package:su35_ecommerce_app/views/product_page.dart';
import 'package:su35_ecommerce_app/views/profile_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int index = 0;
  final pages = const [
    HomePage(),
    ProductPage(),
    CartPage(),
    FavoritePage(),
    ProfilePage(),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // body: IndexedStack(index: index, children: pages),
      body: pages[index],
      bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.red,
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          currentIndex: index,
          onTap: (int currentIndex){
            setState(() {
              index = currentIndex;
            });
          },
          items:[
            BottomNavigationBarItem(
                icon: Icon(Icons.home),
              label: 'Home'
            ),
            BottomNavigationBarItem(
                icon: Icon(Icons.grid_view),
                label: 'Product'
            ),
            BottomNavigationBarItem(
                icon: Icon(Icons.shopping_cart),
                label: 'Cart'
            ),
            BottomNavigationBarItem(
                icon: Icon(Icons.favorite),
                label: 'Favorite'
            ),
            BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'Profile'
            ),
          ]),
    );
  }
}
