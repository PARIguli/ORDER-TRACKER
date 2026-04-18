import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/order.dart';
import '../models/product.dart';

class AddOrderScreen extends StatefulWidget {
  final VoidCallback onSaved;
  final Order? editOrder;
  const AddOrderScreen({super.key, required this.onSaved, this.editOrder});
  @override
  State<AddOrderScreen> createState() => _AddOrderScreenState();
}

class _AddOrderScreenState extends State<AddOrderScreen> {
  final db = DatabaseHelper.instance;
  final _nameCtrl = TextEditingController();
  final _productCtrl = TextEditingController();
  final _sizeCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '1');
  List<Product> products = [];
  String _selectedProduct = '';
  String _orderStatus = 'pending';
  String _payStatus = 'pending';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadProducts();
    if (widget.editOrder != null) {
      final o = widget.editOrder!;
      _nameCtrl.text = o.customerName;
      _productCtrl.text = o.productName;
      _sizeCtrl.text = o.size;
      _priceCtrl.text = o.price > 0 ? o.price.toStringAsFixed(0) : '';
      _qtyCtrl.text = o.quantity.toString();
      _orderStatus = o.orderStatus;
      _payStatus = o.paymentStatus;
      _selectedProduct = o.productName;
    }
  }

  Future<void> _loadProducts() async {
    final p = await db.getAllProducts();
    setState(() => products = p);
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final product = _productCtrl.text.trim();
    if (name.isEmpty || product.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please enter customer name and product')));
      return;
    }
    setState(() => _saving = true);
    final order = Order(
      id: widget.editOrder?.id,
      customerName: name,
      productName: product,
      size: _sizeCtrl.text.trim(),
      quantity: int.tryParse(_qtyCtrl.text) ?? 1,
      price: double.tryParse(_priceCtrl.text) ?? 0,
      orderStatus: _orderStatus,
      paymentStatus: _payStatus,
    );
    if (widget.editOrder != null) {
      await db.updateOrder(order);
    } else {
      await db.insertOrder(order);
    }
    setState(() => _saving = false);
    widget.onSaved();
    _clear();
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Order saved!'), backgroundColor: Colors.green));
  }

  void _clear() {
    _nameCtrl.clear();
    _productCtrl.clear();
    _sizeCtrl.clear();
    _priceCtrl.clear();
    _qtyCtrl.text = '1';
    setState(() {
      _selectedProduct = '';
      _orderStatus = 'pending';
      _payStatus = 'pending';
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(widget.editOrder != null ? 'Edit order' : 'New order',
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          _label('Customer name'),
          TextField(
              controller: _nameCtrl,
              decoration: _dec('e.g. Sara Ahmed'),
              textCapitalization: TextCapitalization.words),
          const SizedBox(height: 12),
          _label('Product — tap to select'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: products
                .map((p) => GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedProduct = p.name;
                          _productCtrl.text = p.name;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _selectedProduct == p.name
                              ? Colors.indigo[600]
                              : Colors.grey[100],
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: _selectedProduct == p.name
                                  ? Colors.indigo[600]!
                                  : Colors.grey[300]!),
                        ),
                        child: Text(p.name,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: _selectedProduct == p.name
                                  ? Colors.white
                                  : Colors.grey[800],
                            )),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 8),
          TextField(
              controller: _productCtrl,
              decoration: _dec('Or type product name')),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  _label('Size / detail'),
                  TextField(
                      controller: _sizeCtrl,
                      decoration: _dec('e.g. M, 42, Large')),
                ])),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  _label('Quantity'),
                  TextField(
                      controller: _qtyCtrl,
                      decoration: _dec('1'),
                      keyboardType: TextInputType.number),
                ])),
          ]),
          const SizedBox(height: 12),
          _label('Price (Rs.)'),
          TextField(
              controller: _priceCtrl,
              decoration: _dec('0'),
              keyboardType: TextInputType.number),
          const SizedBox(height: 16),
          if (widget.editOrder != null) ...[
            _label('Order status'),
            _segmented(['pending', 'delivered'], ['Order pending', 'Delivered'],
                _orderStatus, (v) => setState(() => _orderStatus = v)),
            const SizedBox(height: 12),
            _label('Payment status'),
            _segmented(
                ['pending', 'received'],
                ['Cash pending', 'Cash received'],
                _payStatus,
                (v) => setState(() => _payStatus = v)),
            const SizedBox(height: 16),
          ],
          ElevatedButton(
            onPressed: _saving ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo[600],
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: _saving
                ? const CircularProgressIndicator(color: Colors.white)
                : Text(widget.editOrder != null ? 'Update order' : 'Save order',
                    style: const TextStyle(fontSize: 15)),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500)),
      );

  InputDecoration _dec(String hint) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      );

  Widget _segmented(List<String> values, List<String> labels, String current,
      ValueChanged<String> onChanged) {
    return Row(
        children: List.generate(
            values.length,
            (i) => Expanded(
                  child: GestureDetector(
                    onTap: () => onChanged(values[i]),
                    child: Container(
                      margin:
                          EdgeInsets.only(right: i < values.length - 1 ? 8 : 0),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: current == values[i]
                            ? Colors.indigo[600]
                            : Colors.grey[100],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(labels[i],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: current == values[i]
                                ? Colors.white
                                : Colors.grey[700],
                          )),
                    ),
                  ),
                )));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _productCtrl.dispose();
    _sizeCtrl.dispose();
    _priceCtrl.dispose();
    _qtyCtrl.dispose();
    super.dispose();
  }
}
