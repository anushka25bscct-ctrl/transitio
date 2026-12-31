import 'package:material_ui/material_ui.dart';

import '../models/discount_slab.dart';
import '../theme/app_theme.dart';

class DiscountSlabsScreen extends StatelessWidget {
  const DiscountSlabsScreen({
    super.key,
    required this.slabs,
    required this.onAddSlab,
    required this.onUpdateSlab,
    required this.onDeleteSlab,
  });

  final List<DiscountSlab> slabs;
  final ValueChanged<DiscountSlab> onAddSlab;
  final ValueChanged<DiscountSlab> onUpdateSlab;
  final ValueChanged<String> onDeleteSlab;

  Future<void> _showSlabForm(
    BuildContext context, {
    DiscountSlab? existing,
  }) async {
    final result = await showModalBottomSheet<DiscountSlab>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _DiscountSlabFormSheet(existing: existing),
    );

    if (result == null) return;
    if (existing == null) {
      onAddSlab(result);
    } else {
      onUpdateSlab(result);
    }
  }

  Future<void> _confirmDelete(BuildContext context, DiscountSlab slab) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Discount Slab'),
        content: Text(
          'Are you sure you want to delete the ${slab.rangeLabel} qty (${slab.discountPercent.toStringAsFixed(1)}%) slab?',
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
      onDeleteSlab(slab.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sorted = [...slabs]
      ..sort((a, b) => a.minQuantity.compareTo(b.minQuantity));

    return Scaffold(
      appBar: AppBar(title: const Text('Discount Slabs')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showSlabForm(context),
        backgroundColor: AppTheme.royalBlue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Slab'),
      ),
      body: SafeArea(
        child: sorted.isEmpty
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
                              Icons.percent_rounded,
                              color: AppTheme.royalBlue,
                              size: 30,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'No discount slabs yet',
                            style: TextStyle(
                              color: AppTheme.navy,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Start empty with no predefined rules. Tap "Add Slab" to define quantity-based discounts manually.',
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
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                itemCount: sorted.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final slab = sorted[index];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 46,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppTheme.paleBlue,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              '${slab.discountPercent.toStringAsFixed(slab.discountPercent.truncateToDouble() == slab.discountPercent ? 0 : 1)}%',
                              style: const TextStyle(
                                color: AppTheme.royalBlue,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Quantity: ${slab.rangeLabel}',
                                  style: const TextStyle(
                                    color: AppTheme.navy,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${slab.discountPercent.toStringAsFixed(2)}% discount applied',
                                  style: const TextStyle(
                                    color: AppTheme.muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                _showSlabForm(context, existing: slab),
                            tooltip: 'Edit slab',
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: AppTheme.navy,
                              size: 20,
                            ),
                          ),
                          IconButton(
                            onPressed: () => _confirmDelete(context, slab),
                            tooltip: 'Delete slab',
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: Color(0xFFB42318),
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _DiscountSlabFormSheet extends StatefulWidget {
  const _DiscountSlabFormSheet({this.existing});

  final DiscountSlab? existing;

  @override
  State<_DiscountSlabFormSheet> createState() => _DiscountSlabFormSheetState();
}

class _DiscountSlabFormSheetState extends State<_DiscountSlabFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _minController;
  late final TextEditingController _maxController;
  late final TextEditingController _percentController;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _minController = TextEditingController(
      text: existing != null ? '${existing.minQuantity}' : '',
    );
    _maxController = TextEditingController(
      text: existing?.maxQuantity != null ? '${existing!.maxQuantity}' : '',
    );
    _percentController = TextEditingController(
      text: existing != null ? existing.discountPercent.toStringAsFixed(2) : '',
    );
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    _percentController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final minQty = int.parse(_minController.text.trim());
    final maxText = _maxController.text.trim();
    final maxQty = maxText.isEmpty ? null : int.parse(maxText);
    final percent = double.parse(_percentController.text.trim());

    final slab = DiscountSlab(
      id: widget.existing?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      minQuantity: minQty,
      maxQuantity: maxQty,
      discountPercent: percent,
    );
    Navigator.of(context).pop(slab);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 20, 24, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEditing ? 'Edit Discount Slab' : 'Add Discount Slab',
                style: const TextStyle(
                  color: AppTheme.navy,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _minController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        final parsed = int.tryParse(value?.trim() ?? '');
                        if (parsed == null || parsed < 1) {
                          return 'Enter min ≥ 1';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        labelText: 'Min Quantity',
                        hintText: 'e.g. 10',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _maxController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (text.isEmpty) return null;
                        final parsed = int.tryParse(text);
                        final minQty = int.tryParse(_minController.text.trim());
                        if (parsed == null ||
                            (minQty != null && parsed < minQty)) {
                          return 'Must be ≥ min';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        labelText: 'Max Qty (opt.)',
                        hintText: 'No limit',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _percentController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.done,
                validator: (value) {
                  final parsed = double.tryParse(value?.trim() ?? '');
                  if (parsed == null || parsed < 0 || parsed > 100) {
                    return 'Enter a percentage between 0 and 100';
                  }
                  return null;
                },
                decoration: const InputDecoration(
                  labelText: 'Discount Percentage (%)',
                  hintText: '0 – 100',
                ),
              ),
              const SizedBox(height: 22),
              FilledButton(
                onPressed: _save,
                child: Text(isEditing ? 'Save Changes' : 'Add Slab'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
