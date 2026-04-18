import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/database_helper.dart';
import '../models/order.dart';
import 'orders_screen.dart';
import 'add_order_screen.dart';
import 'products_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final db = DatabaseHelper.instance;
  Map<String, dynamic> stats = {};
  List<Order> recentOrders = [];
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final s = await db.getStats();
      final orders = await db.getAllOrders();
      if (mounted) {
        setState(() {
          stats = s;
          recentOrders = orders.take(5).toList();
        });
      }
    } catch (e) {
      debugPrint('Load error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F6),
      body: _buildBody(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) async {
          setState(() => _selectedIndex = i);
          await _load();
        },
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.list_outlined),
              selectedIcon: Icon(Icons.list),
              label: 'Orders'),
          NavigationDestination(
              icon: Icon(Icons.add_circle_outline),
              selectedIcon: Icon(Icons.add_circle),
              label: 'Add'),
          NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2),
              label: 'Products'),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildHome();
      case 1:
        return OrdersScreen(onRefresh: _load);
      case 2:
        return AddOrderScreen(onSaved: () async {
          await _load();
          setState(() => _selectedIndex = 0);
        });
      case 3:
        return ProductsScreen(onRefresh: _load);
      default:
        return _buildHome();
    }
  }

  Widget _buildHome() {
    final fmt = NumberFormat('#,##0', 'en_PK');
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Order Tracker',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text('Pull down to refresh',
                style: TextStyle(fontSize: 13, color: Colors.grey[500])),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.5,
              children: [
                _statCard('Total orders', '${stats['total'] ?? 0}',
                    Colors.blue[50]!, Colors.blue[700]!),
                _statCard('Order pending', '${stats['orderPending'] ?? 0}',
                    Colors.orange[50]!, Colors.orange[700]!),
                _statCard(
                    'Cash pending',
                    'Rs.${fmt.format(stats['pendingAmount'] ?? 0)}',
                    Colors.red[50]!,
                    Colors.red[700]!),
                _statCard(
                    'Cash collected',
                    'Rs.${fmt.format(stats['collected'] ?? 0)}',
                    Colors.green[50]!,
                    Colors.green[700]!),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => setState(() => _selectedIndex = 2),
              icon: const Icon(Icons.add),
              label: const Text('Add new order'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo[600],
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 20),
            if (recentOrders.isNotEmpty) ...[
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Recent orders',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                TextButton(
                    onPressed: () => setState(() => _selectedIndex = 1),
                    child: const Text('See all')),
              ]),
              const SizedBox(height: 8),
              ...recentOrders.map((o) => _orderTile(o)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statCard(String label, String value, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label,
                style: TextStyle(fontSize: 11, color: fg.withOpacity(0.8)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600, color: fg),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ]),
    );
  }

  Widget _orderTile(Order o) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!)),
      child: Row(children: [
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(o.customerName,
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          Text('${o.productName}${o.size.isNotEmpty ? " · ${o.size}" : ""}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          _badge(
              o.orderStatus == 'pending' ? 'Pending' : 'Delivered',
              o.orderStatus == 'pending'
                  ? Colors.orange[100]!
                  : Colors.green[100]!,
              o.orderStatus == 'pending'
                  ? Colors.orange[800]!
                  : Colors.green[800]!),
          const SizedBox(height: 4),
          _badge(
              o.paymentStatus == 'pending' ? 'Unpaid' : 'Paid',
              o.paymentStatus == 'pending'
                  ? Colors.red[100]!
                  : Colors.teal[100]!,
              o.paymentStatus == 'pending'
                  ? Colors.red[800]!
                  : Colors.teal[800]!),
        ]),
      ]),
    );
  }

  Widget _badge(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(text,
          style:
              TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
    );
  }
}
