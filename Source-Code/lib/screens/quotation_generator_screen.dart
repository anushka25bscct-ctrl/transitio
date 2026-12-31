import 'package:material_ui/material_ui.dart';

import '../models/discount_slab.dart';
import '../models/product.dart';
import '../models/quotation.dart';
import '../theme/app_theme.dart';
import '../utils/discount_calculator.dart';
import 'quotation_summary_screen.dart';

class QuotationGeneratorScreen extends StatefulWidget {
  const QuotationGeneratorScreen({
    super.key,
    required this.products,
    required this.discountSlabs,
    required this.onCreateQuotation,
  });

  final List<Product> products;
  final List<DiscountSlab> discountSlabs;
  final ValueChanged<Quotation> onCreateQuotation;

  @override
  State<QuotationGeneratorScreen> createState() =>
      _QuotationGeneratorScreenState();
}

class _QuotationGeneratorScreenState extends State<QuotationGeneratorScreen> {
  final _customerController = TextEditingController();
  final _quantityController = TextEditingController();
  final List<QuotationItem> _items = [];
  Product? _selectedProduct;

  @override
  void dispose() {
    _customerController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _addItem() {
    final product = _selectedProduct;
    final quantity = int.tryParse(_quantityController.text.trim());

    if (product == null) {
      _showMessage('Please select a product first.');
      return;
    }
    if (quantity == null || quantity < 1) {
      _showMessage('Please enter a valid quantity (1 or more).');
      return;
    }

    final calc = DiscountCalculator.calculate(
      unitPrice: product.price,
      quantity: quantity,
      slabs: widget.discountSlabs,
    );

    setState(() {
      _items.add(QuotationItem(product: product, calculation: calc));
      _quantityController.clear();
    });
  }

  void _removeItem(int index) {
    setState(() => _items.removeAt(index));
  }

  void _generateQuotation() {
    if (_items.isEmpty) {
      _showMessage('Add at least one item before generating a quotation.');
      return;
    }

    final quotation = Quotation(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      customerName: _customerController.text.trim(),
      createdAt: DateTime.now(),
      items: List<QuotationItem>.from(_items),
    );

    widget.onCreateQuotation(quotation);

    setState(() {
      _items.clear();
      _customerController.clear();
      _quantityController.clear();
      _selectedProduct = null;
    });

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuotationSummaryScreen(quotation: quotation),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  double get _subtotal =>
      (_items.fold(0.0, (sum, item) => sum + item.subtotal) * 100)
          .roundToDouble() /
      100;

  double get _totalDiscount =>
      (_items.fold(0.0, (sum, item) => sum + item.discountAmount) * 100)
          .roundToDouble() /
      100;

  double get _grandTotal =>
      (_items.fold(0.0, (sum, item) => sum + item.finalTotal) * 100)
          .roundToDouble() /
      100;

  @override
  Widget build(BuildContext context) {
    if (widget.products.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Create Quote')),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: AppTheme.paleBlue,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(
                          Icons.note_add_outlined,
                          color: AppTheme.royalBlue,
                          size: 30,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No products available',
                        style: TextStyle(
                          color: AppTheme.navy,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Add products in the Products tab first so you can select them when creating a quotation.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppTheme.muted,
                          fontSize: 13,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final activeSelection = widget.products.contains(_selectedProduct)
        ? _selectedProduct
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Create Quote')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Customer Details',
                      style: TextStyle(
                        color: AppTheme.navy,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _customerController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Customer Name (optional)',
                        hintText: 'Enter customer or company name',
                        prefixIcon: Icon(
                          Icons.person_outline_rounded,
                          color: AppTheme.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Add Line Item',
                      style: TextStyle(
                        color: AppTheme.navy,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<Product>(
                      initialValue: activeSelection,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Select Product',
                        hintText: 'Choose a user-added product',
                      ),
                      items: widget.products
                          .map(
                            (product) => DropdownMenuItem<Product>(
                              value: product,
                              child: Text(
                                '${product.name} (${product.price.toStringAsFixed(2)} / ${product.unit})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setState(() => _selectedProduct = value),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _quantityController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Quantity',
                              hintText: 'Enter qty',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        FilledButton.icon(
                          onPressed: _addItem,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 54),
                          ),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Add'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (_items.isNotEmpty) ...[
              const Text(
                'Quotation Items',
                style: TextStyle(
                  color: AppTheme.navy,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              ...List.generate(_items.length, (index) {
                final item = _items[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.product.name,
                                  style: const TextStyle(
                                    color: AppTheme.navy,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${item.quantity} × ${item.product.price.toStringAsFixed(2)} = ${item.subtotal.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    color: AppTheme.muted,
                                    fontSize: 12,
                                  ),
                                ),
                                if (item.calculation.hasDiscount)
                                  Text(
                                    'Bulk discount (${item.discountPercent.toStringAsFixed(1)}%): -${item.discountAmount.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      color: AppTheme.royalBlue,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Text(
                            item.finalTotal.toStringAsFixed(2),
                            style: const TextStyle(
                              color: AppTheme.navy,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          IconButton(
                            onPressed: () => _removeItem(index),
                            tooltip: 'Remove item',
                            icon: const Icon(
                              Icons.close_rounded,
                              color: Color(0xFFB42318),
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      _SummaryRow(
                        label: 'Subtotal',
                        value: _subtotal.toStringAsFixed(2),
                      ),
                      const SizedBox(height: 8),
                      _SummaryRow(
                        label: 'Bulk Discount',
                        value: '-${_totalDiscount.toStringAsFixed(2)}',
                        valueColor: AppTheme.royalBlue,
                      ),
                      const Divider(height: 22),
                      _SummaryRow(
                        label: 'Grand Total',
                        value: _grandTotal.toStringAsFixed(2),
                        bold: true,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _generateQuotation,
                icon: const Icon(Icons.description_outlined, size: 19),
                label: const Text('Generate Quotation'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: bold ? AppTheme.navy : AppTheme.muted,
            fontSize: bold ? 15 : 13,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? AppTheme.navy,
            fontSize: bold ? 18 : 14,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
