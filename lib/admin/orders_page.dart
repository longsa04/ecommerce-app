import 'package:flutter/material.dart';
import 'package:su35_ecommerce_app/admin/admin_widgets.dart';
import 'package:su35_ecommerce_app/admin/order_detail_page.dart';
import 'package:su35_ecommerce_app/data/app_data.dart';
import 'package:su35_ecommerce_app/services/order_service.dart';
import 'package:su35_ecommerce_app/widgets/status_badge.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  bool isLoading = true;
  String errorMessage = '';
  List allOrders = [];
  String filterStatus = 'all';

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  Future<void> loadOrders() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });
    try {
      allOrders = await fetchAllOrders();
    } catch (e) {
      errorMessage = dbErrorMessage(e);
    }
    if (!mounted) return;
    setState(() {
      isLoading = false;
    });
  }

  List filteredOrders() {
    if (filterStatus == 'all') return allOrders;
    var result = [];
    for (var order in allOrders) {
      if (order['status'] == filterStatus) result.add(order);
    }
    return result;
  }

  // How many orders have this status (shown on the filter chips)
  int countStatus(String status) {
    if (status == 'all') return allOrders.length;
    int count = 0;
    for (var order in allOrders) {
      if (order['status'] == status) count++;
    }
    return count;
  }

  Future<void> openDetail(Map order) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => OrderDetailPage(order: order)),
    );
    if (changed == true) loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        buildPageHeader('Orders', 'Customer orders from the app. Click an order to manage it.', [
          IconButton(onPressed: loadOrders, icon: Icon(Icons.refresh), tooltip: 'Refresh'),
        ]),
        Expanded(
          child: isLoading || errorMessage.isNotEmpty
              ? buildLoadingOrError(isLoading, errorMessage, loadOrders)
              : ListView(
                  children: [
                    buildFilterChips(),
                    buildCard(child: buildTable()),
                    SizedBox(height: 20),
                  ],
                ),
        ),
      ],
    );
  }

  // ---------- STATUS FILTER ----------
  Widget buildFilterChips() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 25, vertical: 5),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var status in ['all', ...orderStatuses])
            ChoiceChip(
              label: Text('${capitalize(status)} (${countStatus(status)})'),
              selected: filterStatus == status,
              selectedColor: Colors.red,
              showCheckmark: false,
              labelStyle: TextStyle(color: filterStatus == status ? Colors.white : Colors.black),
              onSelected: (value) {
                setState(() {
                  filterStatus = status;
                });
              },
            ),
        ],
      ),
    );
  }

  // ---------- TABLE ----------
  Widget buildTable() {
    final list = filteredOrders();
    if (list.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(30),
        child: Center(child: Text('No orders', style: TextStyle(color: Colors.grey))),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        showCheckboxColumn: false,
        columns: [
          DataColumn(label: Text('Order')),
          DataColumn(label: Text('Date')),
          DataColumn(label: Text('Customer')),
          DataColumn(label: Text('Items'), numeric: true),
          DataColumn(label: Text('Total'), numeric: true),
          DataColumn(label: Text('Payment')),
          DataColumn(label: Text('Paid?')),
          DataColumn(label: Text('Status')),
        ],
        rows: [
          for (var order in list)
            DataRow(
              // click anywhere on the row to open the order
              onSelectChanged: (value) => openDetail(order),
              cells: [
                DataCell(Text('${order['id']}', style: TextStyle(fontWeight: FontWeight.bold))),
                DataCell(Text('${order['date']}')),
                DataCell(Text('${order['name']}')),
                DataCell(Text('${(order['items'] as List).length}')),
                DataCell(Text(formatPrice(order['total']))),
                DataCell(Text('${order['payment']}')),
                DataCell(StatusBadge('${order['paymentStatus']}')),
                DataCell(StatusBadge('${order['status']}')),
              ],
            ),
        ],
      ),
    );
  }
}
