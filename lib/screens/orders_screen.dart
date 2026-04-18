import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/database_helper.dart';
import '../models/order.dart';
import 'add_order_screen.dart';

class OrdersScreen extends StatefulWidget {
  final Future<void> Function() onRefresh;
  const OrdersScreen({super.key, required this.onRefresh});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final db = DatabaseHelper.instance;
  List<Order> orders = [];
  String _search = '';
  String? _orderFilter;
  String? _payFilter;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await db.getFilteredOrders(
      orderStatus: _orderFilter,
      paymentStatus: _payFilter,
      search: _search.isEmpty ? null : _search,
    );
    if (mounted) setState(() => orders = result);
  }

  Future<void> _toggleOrderStatus(Order o) async {
    await db.updateOrder(o.copyWith(
        orderStatus: o.orderStatus == 'pending' ? 'delivered' : 'pending'));
    await _load();
    await widget.onRefresh();
  }

  Future<void> _togglePayStatus(Order o) async {
    await db.updateOrder(o.copyWith(
        paymentStatus: o.paymentStatus == 'pending' ? 'received' : 'pending'));
    await _load();
    await widget.onRefresh();
  }

  Future<void> _delete(Order o) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete order?'),
        content: Text('Delete order for ${o.customerName}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      await db.deleteOrder(o.id!);
      await _load();
      await widget.onRefresh();
    }
  }

  void _openEdit(Order o) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.85,
          child: AddOrderScreen(
              editOrder: o,
              onSaved: () async {
                Navigator.pop(context);
                await _load();
                await widget.onRefresh();
              }),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('d MMM');
    final fmtAmt = NumberFormat('#,##0', 'en_PK');
    return SafeArea(
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(children: [
            Row(children: [
              Expanded(
                  child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: 'Search by name or product...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
                onChanged: (v) {
                  _search = v;
                  _load();
                },
              )),
            ]),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                _chip('All', _orderFilter == null && _payFilter == null, () {
                  _orderFilter = null;
                  _payFilter = null;
                  _load();
                }),
                _chip('Order pending', _orderFilter == 'pending', () {
                  _orderFilter = _orderFilter == 'pending' ? null : 'pending';
                  _payFilter = null;
                  _load();
                }),
                _chip('Delivered', _orderFilter == 'delivered', () {
                  _orderFilter =
                      _orderFilter == 'delivered' ? null : 'delivered';
                  _payFilter = null;
                  _load();
                }),
                _chip('Cash pending', _payFilter == 'pending', () {
                  _payFilter = _payFilter == 'pending' ? null : 'pending';
                  _orderFilter = null;
                  _load();
                }),
                _chip('Cash received', _payFilter == 'received', () {
                  _payFilter = _payFilter == 'received' ? null : 'received';
                  _orderFilter = null;
                  _load();
                }),
              ]),
            ),
          ]),
        ),
        Expanded(
          child: orders.isEmpty
              ? Center(
                  child: Text('No orders found',
                      style: TextStyle(color: Colors.grey[500])))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: orders.length,
                    itemBuilder: (_, i) {
                      final o = orders[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                      Text(o.customerName,
                                          style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 2),
                                      Text(
                                          '${o.productName}${o.size.isNotEmpty ? " · ${o.size}" : ""}${o.quantity > 1 ? " · Qty ${o.quantity}" : ""}',
                                          style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.grey[600])),
                                      if (o.price > 0)
                                        Text(
                                            'Rs.${fmtAmt.format(o.price * o.quantity)}',
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[500])),
                                    ])),
                                Text(fmt.format(o.createdAt),
                                    style: TextStyle(
                                        fontSize: 11, color: Colors.grey[400])),
                              ]),
                              const SizedBox(height: 10),
                              Row(children: [
                                Flexible(
                                  child: _tapBadge(
                                    o.orderStatus == 'pending'
                                        ? 'Pending'
                                        : 'Delivered',
                                    o.orderStatus == 'pending'
                                        ? Colors.orange[100]!
                                        : Colors.green[100]!,
                                    o.orderStatus == 'pending'
                                        ? Colors.orange[800]!
                                        : Colors.green[800]!,
                                    () => _toggleOrderStatus(o),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: _tapBadge(
                                    o.paymentStatus == 'pending'
                                        ? 'Unpaid'
                                        : 'Paid',
                                    o.paymentStatus == 'pending'
                                        ? Colors.red[100]!
                                        : Colors.teal[100]!,
                                    o.paymentStatus == 'pending'
                                        ? Colors.red[800]!
                                        : Colors.teal[800]!,
                                    () => _togglePayStatus(o),
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                    icon: const Icon(Icons.edit_outlined,
                                        size: 18),
                                    onPressed: () => _openEdit(o),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints()),
                                const SizedBox(width: 12),
                                IconButton(
                                    icon: Icon(Icons.delete_outline,
                                        size: 18, color: Colors.red[400]),
                                    onPressed: () => _delete(o),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints()),
                              ]),
                            ]),
                      );
                    },
                  ),
                ),
        ),
      ]),
    );
  }

  Widget _chip(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? Colors.indigo[600] : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: active ? Colors.white : Colors.grey[700])),
      ),
    );
  }

  Widget _tapBadge(String text, Color bg, Color fg, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(text,
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
      ),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }
}
