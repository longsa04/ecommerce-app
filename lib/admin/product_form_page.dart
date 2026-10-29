import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:su35_ecommerce_app/admin/admin_widgets.dart';
import 'package:su35_ecommerce_app/services/product_service.dart';
import 'package:su35_ecommerce_app/services/storage_service.dart';
import 'package:su35_ecommerce_app/widgets/product_image.dart';

// Add a new product, or edit one. Includes the image upload.
class ProductFormPage extends StatefulWidget {
  final Map? product; // null = add new
  final List categories; // for the category dropdown

  const ProductFormPage({super.key, this.product, required this.categories});

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  // The Form key lets us run all validators at once with validate()
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final brandController = TextEditingController();
  final priceController = TextEditingController();
  final stockController = TextEditingController(text: '10');
  final specsController = TextEditingController();
  final descriptionController = TextEditingController();

  int? categoryId;
  bool isPopular = false;
  bool isNew = true;
  bool isActive = true;

  String currentImageUrl = ''; // image already saved (when editing)
  Uint8List? newImageBytes; // image picked now, not uploaded yet
  String newImageName = '';

  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    // editing: fill the boxes with the current values
    final product = widget.product;
    if (product != null) {
      nameController.text = product['name'] ?? '';
      brandController.text = product['brand'] ?? '';
      priceController.text = '${product['price']}';
      stockController.text = '${product['stock']}';
      specsController.text = List<String>.from(product['specs'] ?? []).join('\n');
      descriptionController.text = product['description'] ?? '';
      categoryId = product['category_id'];
      isPopular = product['is_popular'];
      isNew = product['is_new'];
      isActive = product['is_active'];
      currentImageUrl = product['image_url'] ?? '';
    }
  }

  // Let the admin choose a picture from the computer.
  // maxWidth makes big photos smaller, so the app loads them faster.
  Future<void> pickImage() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 85,
    );
    if (file == null) return; // the admin closed the window
    final bytes = await file.readAsBytes();
    setState(() {
      newImageBytes = bytes;
      newImageName = file.name;
    });
  }

  Future<void> save() async {
    // run every validator in the form; stop if one fails
    if (!formKey.currentState!.validate()) return;
    if (newImageBytes == null && currentImageUrl.isEmpty) {
      showSnack(context, 'Please upload a product image');
      return;
    }

    setState(() {
      isSaving = true;
    });
    try {
      // 1. upload the new image first (if the admin picked one)
      String imageUrl = currentImageUrl;
      if (newImageBytes != null) {
        imageUrl = await uploadProductImage(newImageBytes!, newImageName);
      }

      // 2. specs: one per line -> list, skip empty lines
      var specs = <String>[];
      for (var line in specsController.text.split('\n')) {
        if (line.trim().isNotEmpty) specs.add(line.trim());
      }

      // 3. save the product row
      await saveProduct(widget.product?['id'], {
        'name': nameController.text.trim(),
        'brand': brandController.text.trim(),
        'category_id': categoryId,
        'price': double.parse(priceController.text.trim()),
        'stock': int.parse(stockController.text.trim()),
        'specs': specs,
        'description': descriptionController.text.trim(),
        'image_url': imageUrl,
        'is_popular': isPopular,
        'is_new': isNew,
        'is_active': isActive,
      });

      if (!mounted) return;
      showSnack(context, 'Product saved');
      Navigator.pop(context, true); // true = reload the products table
    } catch (e) {
      if (!mounted) return;
      showSnack(context, dbErrorMessage(e));
      setState(() {
        isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product == null ? 'Add Product' : 'Edit Product',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 15),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
              onPressed: isSaving ? null : save,
              icon: isSaving
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : Icon(Icons.save),
              label: Text(isSaving ? 'Saving...' : 'Save Product'),
            ),
          ),
        ],
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: EdgeInsets.symmetric(vertical: 10),
          children: [
            // keep the form a comfortable width on big screens
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 900),
                child: Column(
                  children: [
                    buildImageCard(),
                    buildDetailsCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- IMAGE ----------
  Widget buildImageCard() {
    Widget preview;
    if (newImageBytes != null) {
      preview = Image.memory(newImageBytes!, height: 220, fit: BoxFit.contain);
    } else if (currentImageUrl.isNotEmpty) {
      preview = ProductImage(currentImageUrl, height: 220);
    } else {
      preview = SizedBox(
        height: 220,
        child: Center(child: Icon(Icons.image, size: 80, color: Colors.grey.shade300)),
      );
    }

    return buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Product image', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          SizedBox(height: 10),
          Center(child: preview),
          SizedBox(height: 10),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: isSaving ? null : pickImage,
                icon: Icon(Icons.upload),
                label: Text(currentImageUrl.isEmpty && newImageBytes == null ? 'Upload image' : 'Change image'),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  newImageBytes != null ? 'New: $newImageName (uploads when you press Save)' : 'JPG or PNG, square works best',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------- TEXT FIELDS + SWITCHES ----------
  Widget buildDetailsCard() {
    return buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          SizedBox(height: 10),
          TextFormField(
            controller: nameController,
            decoration: InputDecoration(labelText: 'Product name *', border: OutlineInputBorder()),
            validator: (value) => value == null || value.trim().isEmpty ? 'Name is required' : null,
          ),
          SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: brandController,
                  decoration: InputDecoration(labelText: 'Brand', border: OutlineInputBorder()),
                ),
              ),
              SizedBox(width: 15),
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: categoryId,
                  decoration: InputDecoration(labelText: 'Category *', border: OutlineInputBorder()),
                  items: [
                    for (var category in widget.categories)
                      DropdownMenuItem(value: category['id'] as int, child: Text('${category['name']}')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      categoryId = value;
                    });
                  },
                  validator: (value) => value == null ? 'Choose a category' : null,
                ),
              ),
            ],
          ),
          SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: priceController,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                      labelText: 'Price (USD) *', prefixText: '\$ ', border: OutlineInputBorder()),
                  validator: (value) {
                    final price = double.tryParse('${value?.trim()}');
                    if (price == null) return 'Enter a number, e.g. 1299.99';
                    if (price < 0) return 'Price cannot be negative';
                    return null;
                  },
                ),
              ),
              SizedBox(width: 15),
              Expanded(
                child: TextFormField(
                  controller: stockController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Stock *', border: OutlineInputBorder()),
                  validator: (value) {
                    final stock = int.tryParse('${value?.trim()}');
                    if (stock == null || stock < 0) return 'Enter 0 or more';
                    return null;
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: 15),
          TextFormField(
            controller: specsController,
            minLines: 3,
            maxLines: 6,
            decoration: InputDecoration(
              labelText: 'Specs (one per line)',
              hintText: 'Intel Core i7\n16GB RAM\n1TB SSD',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
          ),
          SizedBox(height: 15),
          TextFormField(
            controller: descriptionController,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: 'Description',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
          ),
          SizedBox(height: 10),
          buildSwitch('Popular (shown in "Popular Products" on Home)', isPopular, (value) => isPopular = value),
          buildSwitch('New (shown in "New Arrivals" on Home)', isNew, (value) => isNew = value),
          buildSwitch('Shown in app (turn off to hide this product)', isActive, (value) => isActive = value),
        ],
      ),
    );
  }

  Widget buildSwitch(String title, bool value, void Function(bool) onChanged) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      value: value,
      activeThumbColor: Colors.red,
      onChanged: (newValue) {
        setState(() {
          onChanged(newValue);
        });
      },
    );
  }
}
