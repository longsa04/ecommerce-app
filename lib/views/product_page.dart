import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/widgets/product_card.dart';

class ProductPage extends StatefulWidget {
  // Which category to show first. 'All' means show everything.
  final String category;

  const ProductPage({super.key, this.category = 'All'});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  String selectedCategory = 'All';
  String searchText = '';

  @override
  void initState() {
    super.initState();
    // initState runs one time when the page opens.
    // We take the category given from the Home page.
    selectedCategory = widget.category;
  }

  // Return only the products that match the category AND the search text
  List getFilteredProducts() {
    var result = [];
    for (var product in products) {
      bool matchCategory =
          selectedCategory == 'All' || product['category'] == selectedCategory;
      bool matchSearch = '${product['name']}'
          .toLowerCase()
          .contains(searchText.toLowerCase());

      if (matchCategory && matchSearch) {
        result.add(product);
      }
    }
    return result;
  }

  // Pull down to get the latest products from the database.
  Future<void> refreshProducts() async {
    try {
      await loadShopData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Cannot refresh. Please check your internet.')),
      );
    }
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final list = getFilteredProducts();

    return Scaffold(
      appBar: AppBar(
        title: Text('Products', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // ---------- SEARCH BOX ----------
          Padding(
            padding: EdgeInsets.fromLTRB(15, 10, 15, 5),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search laptop, mouse, monitor...',
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (value) {
                // Every time the user types, save the text and redraw
                setState(() {
                  searchText = value;
                });
              },
            ),
          ),

          // ---------- CATEGORY CHIPS ----------
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 10),
              itemCount: listCategory.length + 1, // +1 for "All"
              itemBuilder: (context, index) {
                String name;
                if (index == 0) {
                  name = 'All';
                } else {
                  name = '${listCategory[index - 1]['name']}';
                }

                return Padding(
                  padding: EdgeInsets.all(4),
                  child: ChoiceChip(
                    label: Text(name),
                    selected: selectedCategory == name,
                    selectedColor: Colors.red,
                    labelStyle: TextStyle(
                      color: selectedCategory == name ? Colors.white : Colors.black,
                    ),
                    showCheckmark: false,
                    onSelected: (value) {
                      setState(() {
                        selectedCategory = name;
                      });
                    },
                  ),
                );
              },
            ),
          ),

          // ---------- RESULT COUNT ----------
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
            child: Row(
              children: [
                Text('${list.length} products found',
                    style: TextStyle(color: Colors.grey.shade700)),
              ],
            ),
          ),

          // ---------- PRODUCT GRID ----------
          Expanded(
            child: list.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 60, color: Colors.grey),
                        SizedBox(height: 10),
                        Text('No product found', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  )
                : RefreshIndicator(
                  onRefresh: refreshProducts,
                  child: GridView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, // 2 cards in one row
                      mainAxisExtent: 255, // fixed card height on every screen size
                    ),
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      return ProductCard(
                        product: list[index],
                        onChanged: () {
                          setState(() {});
                        },
                      );
                    },
                  ),
                ),
          ),
        ],
      ),
    );
  }
}
