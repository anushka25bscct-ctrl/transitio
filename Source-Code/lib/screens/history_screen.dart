import 'package:material_ui/material_ui.dart';

import '../models/quotation.dart';
import '../theme/app_theme.dart';
import 'quotation_summary_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.onCalculate,
    this.quotations = const [],
    this.onDeleteQuotation,
  });

  final VoidCallback onCalculate;
  final List<Quotation> quotations;
  final ValueChanged<String>? onDeleteQuotation;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _shortId(String id) => id.length > 6 ? id.substring(id.length - 6) : id;

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }

  List<Quotation> get _filteredQuotations {
    final trimmed = _query.trim().toLowerCase();
    if (trimmed.isEmpty) return widget.quotations;
    return widget.quotations.where((q) {
      final customer = q.customerName.toLowerCase();
      final id = 'qt-${_shortId(q.id)}'.toLowerCase();
      final hasProduct =
          q.items.any((i) => i.product.name.toLowerCase().contains(trimmed));
      return customer.contains(trimmed) || id.contains(trimmed) || hasProduct;
    }).toList();
  }

  Future<void> _confirmDelete(BuildContext context, Quotation quotation) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Quotation'),
        content: Text(
          'Are you sure you want to delete QT-${_shortId(quotation.id)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB42318),
              minimumSize: const Size(0, 42),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      widget.onDeleteQuotation?.call(quotation.id);
    }
  }

  void _openSummary(BuildContext context, Quotation quotation) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuotationSummaryScreen(quotation: quotation),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredQuotations;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quotation History'),
        actions: [
          if (widget.quotations.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.paleBlue,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${widget.quotations.length}',
                    style: const TextStyle(
                      color: AppTheme.royalBlue,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: widget.quotations.isEmpty
            ? Center(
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
                              Icons.history_rounded,
                              color: AppTheme.royalBlue,
                              size: 30,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'No quotations yet',
                            style: TextStyle(
                              color: AppTheme.navy,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Generated quotations will appear here automatically. Your history starts empty.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppTheme.muted,
                              fontSize: 13,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 20),
                          FilledButton.icon(
                            onPressed: widget.onCalculate,
                            icon: const Icon(Icons.note_add_outlined, size: 18),
                            label: const Text('Create Quote'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      decoration: InputDecoration(
                        hintText: 'Search by customer, ID, or product',
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppTheme.muted,
                        ),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                                icon: const Icon(
                                  Icons.close_rounded,
                                  color: AppTheme.muted,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                  Expanded(
                    child: items.isEmpty
                        ? const Center(
                            child: Text(
                              'No matching quotations found.',
                              style: TextStyle(
                                color: AppTheme.muted,
                                fontSize: 14,
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                            itemCount: items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final quotation = items[index];
                              final customer =
                                  quotation.customerName.trim().isEmpty
                                      ? 'Walk-in Customer'
                                      : quotation.customerName.trim();
                              return Card(
                                child: InkWell(
                                  onTap: () => _openSummary(context, quotation),
                                  borderRadius: BorderRadius.circular(22),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 46,
                                          height: 46,
                                          decoration: BoxDecoration(
                                            color: AppTheme.paleBlue,
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                          child: const Icon(
                                            Icons.description_outlined,
                                            color: AppTheme.royalBlue,
                                            size: 22,
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'QT-${_shortId(quotation.id)} · $customer',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: AppTheme.navy,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${quotation.items.length} item(s) · ${_formatDate(quotation.createdAt)}',
                                                style: const TextStyle(
                                                  color: AppTheme.muted,
                                                  fontSize: 12,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Total: ${quotation.grandTotal.toStringAsFixed(2)}',
                                                style: const TextStyle(
                                                  color: AppTheme.royalBlue,
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () =>
                                              _openSummary(context, quotation),
                                          tooltip: 'View quotation',
                                          icon: const Icon(
                                            Icons.visibility_outlined,
                                            color: AppTheme.navy,
                                            size: 20,
                                          ),
                                        ),
                                        if (widget.onDeleteQuotation != null)
                                          IconButton(
                                            onPressed: () => _confirmDelete(
                                              context,
                                              quotation,
                                            ),
                                            tooltip: 'Delete quotation',
                                            icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              color: Color(0xFFB42318),
                                              size: 20,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}
