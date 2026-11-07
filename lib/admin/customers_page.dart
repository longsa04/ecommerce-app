import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/admin/admin_widgets.dart';
import 'package:su35_ecommerce_app/admin/customer_detail_page.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/services/customer_service.dart';
import 'package:su35_ecommerce_app/services/order_service.dart';
import 'package:su35_ecommerce_app/services/realtime_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Admin > Customers: every account, with their orders and money spent.
// The admin can help a customer who forgot their password by sending
// a reset email - the customer then chooses the new password themselves.
class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  bool isLoading = true;
  String errorMessage = '';
  List customers = []; // profiles rows
  List allOrders = [];
  String searchText = '';

  late RealtimeChannel liveOrders;

  @override
  void initState() {
    super.initState();
    loadCustomers();
    // order counts and money spent change when customers order
    liveOrders = watchTable('admin-customers', 'orders', () => loadCustomers(quiet: true));
  }

  @override
  void dispose() {
    stopWatching(liveOrders);
    super.dispose();
  }

  // quiet = live update in the background: no spinner, keep what is on screen
  Future<void> loadCustomers({bool quiet = false}) async {
    if (!quiet) {
      setState(() {
        isLoading = true;
        errorMessage = '';
      });
    }
    try {
      final results = await Future.wait([fetchAllProfiles(), fetchAllOrders()]);
      customers = results[0];
      allOrders = results[1];
    } catch (e) {
      if (!quiet) errorMessage = dbErrorMessage(e);
    }
    if (!mounted) return;
    setState(() {
      isLoading = false;
    });
  }

  // Orders of one customer (newest first, like allOrders)
  List ordersOf(Map customer) {
    var result = [];
    for (var order in allOrders) {
      if (order['userId'] == customer['id']) result.add(order);
    }
    return result;
  }

  // Customers that match the search box (name or email)
  List filteredCustomers() {
    var result = [];
    for (var customer in customers) {
      bool match = '${customer['full_name'] ?? ''} ${customer['email'] ?? ''}'
          .toLowerCase()
          .contains(searchText.toLowerCase());
      if (match) result.add(customer);
    }
    return result;
  }

  Future<void> openDetail(Map customer) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CustomerDetailPage(customer: customer, orders: ordersOf(customer)),
      ),
    );
    loadCustomers(quiet: true); // an order status may have changed there
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        buildPageHeader('Customers', 'Everyone with an account. Click a customer to see their orders.', [
          IconButton(onPressed: loadCustomers, icon: Icon(Icons.refresh), tooltip: 'Refresh'),
        ]),
        Expanded(
          child: isLoading || errorMessage.isNotEmpty
              ? buildLoadingOrError(isLoading, errorMessage, loadCustomers)
              : ListView(
                  children: [
                    buildSearch(),
                    buildCard(child: buildTable()),
                    SizedBox(height: 20),
                  ],
                ),
        ),
      ],
    );
  }

  // ---------- SEARCH ----------
  Widget buildSearch() {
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
                hintText: 'Search by name or email',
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
          Text('${filteredCustomers().length} accounts', style: TextStyle(color: Colors.grey.shade700)),
        ],
      ),
    );
  }

  // ---------- TABLE ----------
  Widget buildTable() {
    final list = filteredCustomers();
    if (list.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(30),
        child: Center(child: Text('No customer found', style: TextStyle(color: Colors.grey))),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        showCheckboxColumn: false,
        columns: [
          DataColumn(label: Text('Name')),
          DataColumn(label: Text('Email')),
          DataColumn(label: Text('Role')),
          DataColumn(label: Text('Joined')),
          DataColumn(label: Text('Orders'), numeric: true),
          DataColumn(label: Text('Spent (paid)'), numeric: true),
          DataColumn(label: Text('Last order')),
          DataColumn(label: Text('Password')),
        ],
        rows: [
          for (var customer in list) buildRow(customer),
        ],
      ),
    );
  }

  DataRow buildRow(Map customer) {
    final orders = ordersOf(customer);
    return DataRow(
      // click anywhere on the row to open the customer
      onSelectChanged: (value) => openDetail(customer),
      cells: [
        DataCell(Row(
          children: [
            buildAvatar(customer),
            SizedBox(width: 10),
            Text(customerName(customer), style: TextStyle(fontWeight: FontWeight.w600)),
          ],
        )),
        DataCell(Text('${customer['email'] ?? ''}')),
        DataCell(buildRoleBadge('${customer['role']}')),
        DataCell(Text(formatDate(customer['created_at']).split(' ')[0])),
        DataCell(Text('${orders.length}')),
        DataCell(Text(formatPrice(totalPaid(orders)))),
        DataCell(Text(orders.isEmpty ? '-' : '${orders[0]['date']}')),
        DataCell(IconButton(
          tooltip: 'Send password reset email',
          onPressed: () => sendResetEmail(context, customer),
          icon: Icon(Icons.lock_reset, color: Colors.blue),
        )),
      ],
    );
  }
}
