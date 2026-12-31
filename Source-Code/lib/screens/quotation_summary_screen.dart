import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../models/quotation.dart';
import '../theme/app_theme.dart';

class QuotationSummaryScreen extends StatelessWidget {
  const QuotationSummaryScreen({
    super.key,
    required this.quotation,
  });

  final Quotation quotation;

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/$year  $hour:$minute';
  }

  String get _shortId {
    final id = quotation.id;
    return id.length > 6 ? id.substring(id.length - 6) : id;
  }

  String _buildShareText() {
    final customerLabel = quotation.customerName.trim().isEmpty
        ? 'Walk-in Customer'
        : quotation.customerName.trim();
    final buffer = StringBuffer()
      ..writeln('TRANSITIO QUOTATION')
      ..writeln('ID: QT-$_shortId')
      ..writeln('Date: ${_formatDate(quotation.createdAt)}')
      ..writeln('Customer: $customerLabel')
      ..writeln('----------------------------');

    for (final item in quotation.items) {
      buffer.writeln(
        '${item.product.name} (${item.quantity} ${item.product.unit} × ${item.product.price.toStringAsFixed(2)}) = ${item.subtotal.toStringAsFixed(2)}',
      );
      if (item.calculation.hasDiscount) {
        buffer.writeln(
          '  Bulk Discount (${item.discountPercent.toStringAsFixed(1)}%): -${item.discountAmount.toStringAsFixed(2)}',
        );
      }
      buffer.writeln('  Line Total: ${item.finalTotal.toStringAsFixed(2)}');
    }

    buffer
      ..writeln('----------------------------')
      ..writeln('Subtotal: ${quotation.subtotal.toStringAsFixed(2)}')
      ..writeln(
        'Total Bulk Discount: -${quotation.totalDiscount.toStringAsFixed(2)}',
      )
      ..writeln('GRAND TOTAL: ${quotation.grandTotal.toStringAsFixed(2)}');

    return buffer.toString();
  }

  Future<void> _shareQuotation() async {
    await Share.share(
      _buildShareText(),
      subject: 'Transitio Quotation QT-$_shortId',
    );
  }

  @override
  Widget build(BuildContext context) {
    final customerLabel = quotation.customerName.trim().isEmpty
        ? 'Walk-in Customer'
        : quotation.customerName.trim();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quotation Summary'),
        actions: [
          IconButton(
            onPressed: _shareQuotation,
            tooltip: 'Share quotation',
            icon: const Icon(
              Icons.share_outlined,
              color: AppTheme.navy,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppTheme.navy, AppTheme.royalBlue],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.navy.withValues(alpha: 0.16),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'TRANSITIO',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'QT-$_shortId',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Quotation',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Issued: ${_formatDate(quotation.createdAt)}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppTheme.paleBlue,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.person_outline_rounded,
                        color: AppTheme.royalBlue,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'PREPARED FOR',
                            style: TextStyle(
                              color: AppTheme.muted,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.9,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            customerLabel,
                            style: const TextStyle(
                              color: AppTheme.navy,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Itemized Breakdown',
              style: TextStyle(
                color: AppTheme.navy,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            ...quotation.items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.product.name,
                                style: const TextStyle(
                                  color: AppTheme.navy,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Text(
                              item.finalTotal.toStringAsFixed(2),
                              style: const TextStyle(
                                color: AppTheme.navy,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${item.quantity} ${item.product.unit} × ${item.product.price.toStringAsFixed(2)}  (Subtotal: ${item.subtotal.toStringAsFixed(2)})',
                          style: const TextStyle(
                            color: AppTheme.muted,
                            fontSize: 12,
                          ),
                        ),
                        if (item.calculation.hasDiscount) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Bulk Discount (${item.discountPercent.toStringAsFixed(1)}%): -${item.discountAmount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: AppTheme.royalBlue,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _TotalRow(
                      label: 'Items',
                      value: '${quotation.items.length}',
                    ),
                    const SizedBox(height: 10),
                    _TotalRow(
                      label: 'Subtotal',
                      value: quotation.subtotal.toStringAsFixed(2),
                    ),
                    const SizedBox(height: 10),
                    _TotalRow(
                      label: 'Total Bulk Discount',
                      value: '-${quotation.totalDiscount.toStringAsFixed(2)}',
                      valueColor: AppTheme.royalBlue,
                    ),
                    const Divider(height: 26),
                    _TotalRow(
                      label: 'Grand Total',
                      value: quotation.grandTotal.toStringAsFixed(2),
                      bold: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: _shareQuotation,
              icon: const Icon(Icons.share_outlined, size: 19),
              label: const Text('Share Quotation'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 52),
                foregroundColor: AppTheme.navy,
                side: const BorderSide(color: AppTheme.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({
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
            fontSize: bold ? 16 : 13,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? AppTheme.navy,
            fontSize: bold ? 20 : 14,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
