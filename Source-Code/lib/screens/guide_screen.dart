import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key, required this.onCalculate});

  final VoidCallback onCalculate;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
        children: [
          const Text(
            'THE ESSENTIALS',
            style: TextStyle(
              color: AppTheme.royalBlue,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'A little rain can\ngo a long way.',
            style: TextStyle(
              color: AppTheme.navy,
              fontSize: 30,
              height: 1.12,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Use this simple guide to understand your collection potential.',
            style: TextStyle(color: AppTheme.muted, fontSize: 14, height: 1.45),
          ),
          const SizedBox(height: 23),
          const _GuideStep(
            number: '01',
            icon: Icons.roofing_outlined,
            title: 'Know your roof area',
            detail: 'Your roof is the catchment surface. A larger area can collect more rainfall.',
          ),
          const SizedBox(height: 12),
          const _GuideStep(
            number: '02',
            icon: Icons.cloud_outlined,
            title: 'Check local rainfall',
            detail: 'Annual rainfall is usually listed in millimetres by local weather services.',
          ),
          const SizedBox(height: 12),
          const _GuideStep(
            number: '03',
            icon: Icons.water_drop_outlined,
            title: 'Allow for system losses',
            detail: 'Filters, first-flush diverters, and evaporation reduce the water you can store.',
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppTheme.navy, AppTheme.royalBlue],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.functions_rounded,
                      color: Color(0xFFD8E2FF),
                      size: 19,
                    ),
                    SizedBox(width: 9),
                    Text(
                      'THE QUICK FORMULA',
                      style: TextStyle(
                        color: Color(0xFFD8E2FF),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 13),
                const Text(
                  'Roof area × rainfall × efficiency',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'With area in m² and rainfall in mm, the result is litres.',
                  style: TextStyle(
                    color: Color(0xFFD8E2FF),
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 17),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onCalculate,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.navy,
                    ),
                    icon: const Icon(Icons.calculate_outlined),
                    label: const Text('Try the calculator'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Always check local guidelines for safe collection, storage, and permitted uses.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.muted, fontSize: 11, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _GuideStep extends StatelessWidget {
  const _GuideStep({
    required this.number,
    required this.icon,
    required this.title,
    required this.detail,
  });

  final String number;
  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppTheme.border),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppTheme.paleBlue,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: AppTheme.royalBlue, size: 21),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$number  ·  $title',
                style: const TextStyle(
                  color: AppTheme.navy,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                detail,
                style: const TextStyle(
                  color: AppTheme.muted,
                  fontSize: 12,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
