import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/admin/admin_widgets.dart';
import 'package:su35_ecommerce_app/core/app_icons.dart';
import 'package:su35_ecommerce_app/services/category_service.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  bool isLoading = true;
  String errorMessage = '';
  List categories = [];

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  Future<void> loadCategories() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });
    try {
      categories = await fetchAllCategoriesAdmin();
    } catch (e) {
      errorMessage = dbErrorMessage(e);
    }
    if (!mounted) return;
    setState(() {
      isLoading = false;
    });
  }

  // Open the dialog. category == null means "add new".
  Future<void> openDialog(Map? category) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => CategoryDialog(category: category),
    );
    if (saved == true) loadCategories();
  }

  Future<void> toggleActive(Map category, bool value) async {
    try {
      await setCategoryActive(category['id'], value);
      setState(() {
        category['is_active'] = value;
      });
    } catch (e) {
      if (mounted) showSnack(context, dbErrorMessage(e));
    }
  }

  Future<void> remove(Map category) async {
    if (category['product_count'] > 0) {
      showSnack(context, 'This category still has ${category['product_count']} products. Hide it instead.');
      return;
    }
    bool ok = await confirmDialog(
        context, 'Delete category', 'Delete "${category['name']}"? This cannot be undone.', 'Delete');
    if (!ok) return;
    try {
      await deleteCategory(category['id']);
      if (mounted) showSnack(context, 'Category deleted');
      loadCategories();
    } catch (e) {
      if (mounted) showSnack(context, dbErrorMessage(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        buildPageHeader('Categories', 'Groups of products shown on the app Home page', [
          IconButton(onPressed: loadCategories, icon: Icon(Icons.refresh), tooltip: 'Refresh'),
          SizedBox(width: 10),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => openDialog(null),
            icon: Icon(Icons.add),
            label: Text('Add Category'),
          ),
        ]),
        Expanded(
          child: isLoading || errorMessage.isNotEmpty
              ? buildLoadingOrError(isLoading, errorMessage, loadCategories)
              : SingleChildScrollView(child: buildCard(child: buildTable())),
        ),
      ],
    );
  }

  Widget buildTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal, // scroll sideways on small screens
      child: DataTable(
        columns: [
          DataColumn(label: Text('Icon')),
          DataColumn(label: Text('Name')),
          DataColumn(label: Text('Products'), numeric: true),
          DataColumn(label: Text('Sort order'), numeric: true),
          DataColumn(label: Text('Shown in app')),
          DataColumn(label: Text('Actions')),
        ],
        rows: [
          for (var category in categories)
            DataRow(cells: [
              DataCell(Icon(iconFromName(category['icon_name']), color: Colors.red)),
              DataCell(Text('${category['name']}', style: TextStyle(fontWeight: FontWeight.w600))),
              DataCell(Text('${category['product_count']}')),
              DataCell(Text('${category['sort_order']}')),
              DataCell(Switch(
                value: category['is_active'],
                activeThumbColor: Colors.red,
                onChanged: (value) => toggleActive(category, value),
              )),
              DataCell(Row(
                children: [
                  IconButton(
                    tooltip: 'Edit',
                    onPressed: () => openDialog(category),
                    icon: Icon(Icons.edit, color: Colors.blue),
                  ),
                  IconButton(
                    tooltip: 'Delete',
                    onPressed: () => remove(category),
                    icon: Icon(Icons.delete, color: Colors.red),
                  ),
                ],
              )),
            ]),
        ],
      ),
    );
  }
}

// =====================================================
// Add / Edit dialog
// =====================================================
class CategoryDialog extends StatefulWidget {
  final Map? category; // null = add new

  const CategoryDialog({super.key, this.category});

  @override
  State<CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<CategoryDialog> {
  final nameController = TextEditingController();
  final sortController = TextEditingController(text: '0');
  String iconName = 'category';
  bool isActive = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    // editing: fill the boxes with the current values
    final category = widget.category;
    if (category != null) {
      nameController.text = category['name'];
      sortController.text = '${category['sort_order']}';
      iconName = category['icon_name'];
      isActive = category['is_active'];
    }
  }

  Future<void> save() async {
    String name = nameController.text.trim();
    int? sortOrder = int.tryParse(sortController.text.trim());
    if (name.isEmpty) {
      showSnack(context, 'Please enter a name');
      return;
    }
    if (sortOrder == null) {
      showSnack(context, 'Sort order must be a number');
      return;
    }

    setState(() {
      isSaving = true;
    });
    try {
      await saveCategory(
        id: widget.category?['id'],
        name: name,
        iconName: iconName,
        sortOrder: sortOrder,
        isActive: isActive,
      );
      if (!mounted) return;
      showSnack(context, 'Category saved');
      Navigator.pop(context, true); // true = something changed, reload the list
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
    return AlertDialog(
      title: Text(widget.category == null ? 'Add Category' : 'Edit Category'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: 'Name', border: OutlineInputBorder()),
              ),
              SizedBox(height: 15),
              TextField(
                controller: sortController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Sort order (small number = shown first)',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 15),
              Text('Icon', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              // grid of icons: tap one to choose it
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var entry in appIcons.entries)
                    InkWell(
                      onTap: () {
                        setState(() {
                          iconName = entry.key;
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: iconName == entry.key ? Colors.red : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(entry.value,
                            color: iconName == entry.key ? Colors.white : Colors.black87),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 10),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Shown in app'),
                value: isActive,
                activeThumbColor: Colors.red,
                onChanged: (value) {
                  setState(() {
                    isActive = value;
                  });
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: isSaving ? null : () => Navigator.pop(context, false),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
          onPressed: isSaving ? null : save,
          child: Text(isSaving ? 'Saving...' : 'Save'),
        ),
      ],
    );
  }
}
