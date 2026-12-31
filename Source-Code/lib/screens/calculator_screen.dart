import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _roofAreaController = TextEditingController();
  final _rainfallController = TextEditingController();
  double? _estimatedLitres;

  @override
  void dispose() {
    _roofAreaController.dispose();
    _rainfallController.dispose();
    super.dispose();
  }

  void _calculate() {
    if (!_formKey.currentState!.validate()) return;
    final roofArea = double.parse(_roofAreaController.text);
    final rainfall = double.parse(_rainfallController.text);
    setState(() => _estimatedLitres = roofArea * rainfall * 0.8);
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
        children: [
          const Text(
            'CALCULATOR',
            style: TextStyle(
              color: AppTheme.royalBlue,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Estimate your\nrainwater yield.',
            style: TextStyle(
              color: AppTheme.navy,
              fontSize: 30,
              height: 1.13,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'A quick estimate helps you plan a smarter collection system.',
            style: TextStyle(color: AppTheme.muted, fontSize: 14, height: 1.45),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppTheme.border),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Property details',
                    style: TextStyle(
                      color: AppTheme.navy,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Enter two details to get started.',
                    style: TextStyle(color: AppTheme.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 20),
                  const _FieldLabel(text: 'ROOF CATCHMENT AREA'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _roofAreaController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'e.g. 120',
                      suffixText: 'm²',
                      prefixIcon: Icon(Icons.roofing_outlined),
                    ),
                    validator: _positiveNumber,
                  ),
                  const SizedBox(height: 18),
                  const _FieldLabel(text: 'ANNUAL RAINFALL'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _rainfallController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'e.g. 800',
                      suffixText: 'mm',
                      prefixIcon: Icon(Icons.cloud_outlined),
                    ),
                    validator: _positiveNumber,
                  ),
                  const SizedBox(height: 19),
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: AppTheme.paleBlue,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: AppTheme.royalBlue,
                          size: 19,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'We use an 80% collection efficiency to account for typical system losses.',
                            style: TextStyle(
                              color: AppTheme.navy,
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 19),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _calculate,
                      icon: const Icon(Icons.bolt_rounded),
                      label: const Text('Calculate my estimate'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          _ResultCard(litres: _estimatedLitres),
          const SizedBox(height: 14),
          const Center(
            child: Text(
              'Estimate only. Actual yield varies with weather and system design.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.muted,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String? _positiveNumber(String? value) {
    final number = double.tryParse(value ?? '');
    if (number == null || number <= 0) {
      return 'Enter a number greater than zero';
    }
    return null;
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      color: AppTheme.muted,
      fontSize: 10,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.9,
    ),
  );
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.litres});

  final double? litres;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(21),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppTheme.navy, AppTheme.royalBlue],
      ),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'ESTIMATED COLLECTION',
                style: TextStyle(
                  color: Color(0xFFD8E2FF),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                litres == null ? '— — —' : _formatNumber(litres!),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              Text(
                litres == null ? 'Enter details above' : 'litres per year',
                style: const TextStyle(color: Color(0xFFD8E2FF), fontSize: 12),
              ),
            ],
          ),
        ),
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(17),
          ),
          child: const Icon(
            Icons.water_drop_rounded,
            color: Colors.white,
            size: 27,
          ),
        ),
      ],
    ),
  );

  String _formatNumber(double value) => value
      .toStringAsFixed(0)
      .replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+$)'),
        (match) => '${match[1]},',
      );
}
