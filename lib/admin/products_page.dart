import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/admin/admin_widgets.dart';
import 'package:su35_ecommerce_app/admin/product_form_page.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/services/category_service.dart';
import 'package:su35_ecommerce_app/services/product_service.dart';
import 'package:su35_ecommerce_app/services/realtime_service.dart';
import 'package:su35_ecommerce_app/widgets/product_image.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProductsPage extends StatefulWidget {
  // true = open with the "Low stock only" filter on (from the Overview card)
  final bool lowStockOnly;

  const ProductsPage({super.key, this.lowStockOnly = false});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  bool isLoading = true;
  String errorMessage = '';
  List allProducts = [];
  List categories = [];

  String searchText = '';
  int? filterCategoryId; // null = all categories
  bool lowStockOnly = false;

  late RealtimeChannel liveProducts;

  @override
  void initState() {
    super.initState();
    lowStockOnly = widget.lowStockOnly;
    loadProducts();
    // stock changes when customers order: update the table live
    liveProducts = watchTable('admin-products', 'products', () => loadProducts(quiet: true));
  }

  @override
  void dispose() {
    stopWatching(liveProducts);
    super.dispose();
  }

  // quiet = live update in the background: no spinner, keep what is on screen
  Future<void> loadProducts({bool quiet = false}) async {
    if (!quiet) {
      setState(() {
        isLoading = true;
        errorMessage = '';
      });
    }
    try {
      final results = await Future.wait([fetchAllProductsAdmin(), fetchAllCategoriesAdmin()]);
      allProducts = results[0];
      categories = results[1];
    } catch (e) {
      // a failed background update keeps the old table on screen
      if (!quiet) errorMessage = dbErrorMessage(e);
    }
    if (!mounted) return;
    setState(() {
      isLoading = false;
    });
  }

  // Products that match the search box, the category dropdown AND the low stock switch
  List filteredProducts() {
    var result = [];
    for (var product in allProducts) {
      bool matchSearch = '${product['name']} ${product['brand']}'
          .toLowerCase()
          .contains(searchText.toLowerCase());
      bool matchCategory = filterCategoryId == null || product['category_id'] == filterCategoryId;
      bool matchStock = !lowStockOnly || isLowStock(product);
      if (matchSearch && matchCategory && matchStock) result.add(product);
    }
    return result;
  }

  // Open the form page. product == null means "add new".
  Future<void> openForm(Map? product) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => ProductFormPage(product: product, categories: categories)),
    );
    if (saved == true) loadProducts();
  }

  Future<void> toggleActive(Map product, bool value) async {
    try {
      await setProductActive(product['id'], value);
      setState(() {
        product['is_active'] = value;
      });
    } catch (e) {
      if (mounted) showSnack(context, dbErrorMessage(e));
    }
  }

  Future<void> remove(Map product) async {
    bool ok = await confirmDialog(
        context, 'Delete product', 'Delete "${product['name']}"? This cannot be undone.', 'Delete');
    if (!ok) return;
    try {
      await deleteProduct(product['id']);
      if (mounted) showSnack(context, 'Product deleted');
      loadProducts();
    } catch (e) {
      // products that were already ordered cannot be deleted (order history)
      if (mounted) showSnack(context, dbErrorMessage(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        buildPageHeader('Products', 'Everything customers can buy in the app', [
          IconButton(onPressed: loadProducts, icon: Icon(Icons.refresh), tooltip: 'Refresh'),
          SizedBox(width: 10),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: isLoading ? null : () => openForm(null),
            icon: Icon(Icons.add),
            label: Text('Add Product'),
          ),
        ]),
        Expanded(
          child: isLoading || errorMessage.isNotEmpty
              ? buildLoadingOrError(isLoading, errorMessage, loadProducts)
              : ListView(
                  children: [
                    buildFilters(),
                    buildCard(child: buildTable()),
                    SizedBox(height: 20),
                  ],
                ),
        ),
      ],
    );
  }

  // ---------- SEARCH + CATEGORY FILTER ----------
  Widget buildFilters() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 25, vertical: 5),
      child: Wrap(
        spacing: 15,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 320,
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search by name or brand',
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
            ),
          ),
          SizedBox(
            width: 240,
            child: DropdownButtonFormField<int?>(
              initialValue: filterCategoryId,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              items: [
                DropdownMenuItem(value: null, child: Text('All categories')),
                for (var category in categories)
                  DropdownMenuItem(value: category['id'] as int, child: Text('${category['name']}')),
              ],
              onChanged: (value) {
                setState(() {
                  filterCategoryId = value;
                });
              },
            ),
          ),
          FilterChip(
            label: Text('Low stock only ($lowStockLimit or less)'),
            avatar: Icon(Icons.warning_amber, color: lowStockOnly ? Colors.white : Colors.orange, size: 18),
            selected: lowStockOnly,
            selectedColor: Colors.orange,
            showCheckmark: false,
            labelStyle: TextStyle(color: lowStockOnly ? Colors.white : Colors.black),
            onSelected: (value) {
              setState(() {
                lowStockOnly = value;
              });
            },
          ),
          Text('${filteredProducts().length} products', style: TextStyle(color: Colors.grey.shade700)),
        ],
      ),
    );
  }

  // ---------- TABLE ----------
  Widget buildTable() {
    final list = filteredProducts();
    if (list.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(30),
        child: Center(child: Text('No product found', style: TextStyle(color: Colors.grey))),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        dataRowMinHeight: 60,
        dataRowMaxHeight: 60,
        columns: [
          DataColumn(label: Text('Image')),
          DataColumn(label: Text('Name')),
          DataColumn(label: Text('Category')),
          DataColumn(label: Text('Price'), numeric: true),
          DataColumn(label: Text('Stock'), numeric: true),
          DataColumn(label: Text('Popular')),
          DataColumn(label: Text('New')),
          DataColumn(label: Text('Shown in app')),
          DataColumn(label: Text('Actions')),
        ],
        rows: [
          for (var product in list)
            DataRow(cells: [
              DataCell(ProductImage('${product['image_url'] ?? ''}', width: 50, height: 50)),
              DataCell(SizedBox(
                width: 260,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${product['name']}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    Text('${product['brand'] ?? ''}', style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
                  ],
                ),
              )),
              DataCell(Text('${product['categories']?['name'] ?? '-'}')),
              DataCell(Text(formatPrice((product['price'] as num).toDouble()))),
              DataCell(buildStockBadge(product['stock'])),
              DataCell(buildYesNo(product['is_popular'])),
              DataCell(buildYesNo(product['is_new'])),
              DataCell(Switch(
                value: product['is_active'],
                activeThumbColor: Colors.red,
                onChanged: (value) => toggleActive(product, value),
              )),
              DataCell(Row(
                children: [
                  IconButton(
                    tooltip: 'Edit',
                    onPressed: () => openForm(product),
                    icon: Icon(Icons.edit, color: Colors.blue),
                  ),
                  IconButton(
                    tooltip: 'Delete',
                    onPressed: () => remove(product),
                    icon: Icon(Icons.delete, color: Colors.red),
                  ),
                ],
              )),
            ]),
        ],
      ),
    );
  }

  Widget buildYesNo(bool value) {
    return Icon(value ? Icons.check_circle : Icons.remove,
        color: value ? Colors.green : Colors.grey.shade400, size: 20);
  }
}
