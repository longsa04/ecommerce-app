import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/views/product_page.dart';
import 'package:su35_ecommerce_app/widgets/product_card.dart';

// StatefulWidget because the hearts on the cards can change (setState).
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool isLoading = false;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    // Download data only the first time (not every time we switch tabs).
    if (products.isEmpty) {
      loadData();
    }
  }

  // Get categories and products from the database.
  // showSpinner is false for pull-to-refresh, which has its own spinner.
  Future<void> loadData({bool showSpinner = true}) async {
    setState(() {
      isLoading = showSpinner;
      errorMessage = '';
    });
    try {
      await loadShopData();
    } catch (e) {
      errorMessage = 'Cannot load products. Please check your internet.';
    }
    // the user may have left the page while we were waiting
    if (!mounted) return;
    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '2YN Specter',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('No new notifications')));
            },
            icon: Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: buildBody(),
    );
  }

  // Loading -> spinner. Error -> message + Retry. Otherwise -> the shop.
  Widget buildBody() {
    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off, size: 60, color: Colors.grey),
            SizedBox(height: 10),
            Text(errorMessage, style: TextStyle(color: Colors.grey)),
            SizedBox(height: 10),
            ElevatedButton(onPressed: loadData, child: Text('Retry')),
          ],
        ),
      );
    }

    // Pull down to refresh: get the latest data from the database.
    return RefreshIndicator(
      onRefresh: () => loadData(showSpinner: false),
      child: ListView(
        children: [
          buildBanner(),
          buildTitle('Categories'),
          SizedBox(height: 10),
          buildListCategory(),
          buildTitle('Popular Products'),
          SizedBox(height: 10),
          buildListProduct(getPopularProducts()),
          SizedBox(height: 10),
          buildTitle('New Arrivals'),
          SizedBox(height: 10),
          buildListProduct(getNewProducts()),
          SizedBox(height: 20),
        ],
      ),
    );
  }

  // Open the Product page showing one category.
  // When we come back, setState so the hearts are up to date.
  void openProductPage(String category) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ProductPage(category: category)),
    ).then((value) => setState(() {}));
  }

  // ---------- BANNER ----------
  Widget buildBanner() {
    return Container(
      margin: EdgeInsets.all(15),
      padding: EdgeInsets.all(20),
      height: 170,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'GAMING WEEK',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Level up your setup',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Laptops, monitors & gear',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ],
            ),
          ),
          Image.asset(
            'assets/images/laptop/rog_strix_g18.jpg',
            width: 120,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }

  // ---------- SECTION TITLE ----------
  Widget buildTitle(String title) {
    return Row(
      children: [
        SizedBox(width: 15),
        Text(
          title,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Spacer(),
        GestureDetector(
          onTap: () {
            openProductPage('All');
          },
          child: Text(
            'See All',
            style: TextStyle(fontSize: 14, color: Colors.red),
          ),
        ),
        SizedBox(width: 15),
      ],
    );
  }

  // ---------- CATEGORIES ----------
  Widget buildListCategory() {
    return Container(
      margin: EdgeInsets.only(left: 10),
      height: 110,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: listCategory.length,
        itemBuilder: (context, index) {
          final category = listCategory[index];
          return GestureDetector(
            onTap: () {
              openProductPage('${category['name']}');
            },
            child: SizedBox(
              width: 90,
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(15),
                    margin: EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(color: Colors.grey.shade300, blurRadius: 2),
                      ],
                    ),
                    child: Icon(
                      category['icon'] as IconData,
                      size: 32,
                      color: Colors.red,
                    ),
                  ),
                  Text(
                    '${category['name']}',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ---------- PRODUCT LIST (horizontal) ----------
  Widget buildListProduct(List list) {
    return Container(
      margin: EdgeInsets.only(left: 10),
      height: 260,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 5),
        itemCount: list.length,
        itemBuilder: (context, index) {
          return SizedBox(
            width: 180,
            child: ProductCard(
              product: list[index],
              onChanged: () {
                setState(() {});
              },
            ),
          );
        },
      ),
    );
  }
}
