import 'package:get/get.dart';

import '../../../../app/routes.dart';
import '../../../../domain/models/dhikr_category.dart';
import '../../../core/material.dart';
import '../../../core/ornaments/merlons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/page_layout.dart';
import '../view_models/dhikr_categories_view_model.dart';

class DhikrCategoriesScreen extends StatelessWidget {
  const DhikrCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GetBuilder<DhikrCategoriesViewModel>(
      builder: (model) => StatusBarStyle(
        background: palette.brightness,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            Padding(
              padding: context.pagePadding.copyWith(
                top: MediaQuery.paddingOf(context).top + 16,
                bottom: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  const PageTitle('الأذكار'),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'مجموع الأذكار التي قرأتها',
                        style: AppText.body(15, 24, palette.textMuted),
                      ),
                      Text(
                        model.totalRead,
                        style: AppText.display(26, 40, palette.accent),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            _DaySky(subtitleOf: model.subtitleOf),
            _PersonalRow(
              onTap: () => AppRoutes.openDhikr(DhikrCategory.personal),
            ),
          ],
        ),
      ),
    );
  }
}

/// سماء اليوم من الاستيقاظ إلى النوم، ولكل وقت شريط منها.
class _DaySky extends StatelessWidget {
  const _DaySky({required this.subtitleOf});

  final String Function(DhikrCategory) subtitleOf;

  static const _bandHeight = 116.0;
  static const _bands = [
    DhikrCategory.waking,
    DhikrCategory.morning,
    DhikrCategory.evening,
    DhikrCategory.sleep,
  ];

  /// لون النص بحسب إضاءة الشريط تحته لا بحسب سمة التطبيق وحدها.
  static Color _textColor(DhikrCategory category, bool isNight) {
    const light = Color(0xFFFBF6E8);
    return switch (category) {
      DhikrCategory.waking => isNight ? light : const Color(0xFF1F3034),
      DhikrCategory.morning =>
        isNight ? const Color(0xFF0C1C28) : const Color(0xFF1F3034),
      _ => light,
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isNight = palette.brightness == Brightness.dark;
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            palette.skyAsset,
            fit: BoxFit.fill,
            excludeFromSemantics: true,
            gaplessPlayback: true,
          ),
        ),
        Column(
          children: [
            for (final category in _bands)
              _SkyBand(
                height: _bandHeight,
                color: _textColor(category, isNight),
                title: category.title,
                subtitle: subtitleOf(category),
                onTap: () => AppRoutes.openDhikr(category),
              ),
          ],
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: MerlonEdge(color: palette.background),
        ),
      ],
    );
  }
}

class _SkyBand extends StatelessWidget {
  const _SkyBand({
    required this.height,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final double height;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: height,
            alignment: AlignmentDirectional.centerStart,
            padding: context.pagePadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.display(24, 36, color)),
                Text(subtitle, style: AppText.body(14, 24, color)),
              ],
            ),
          ),
        ),
      );
}

class _PersonalRow extends StatelessWidget {
  const _PersonalRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: context.pagePadding.copyWith(top: 12, bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('أذكاري', style: AppText.display(22, 34, palette.text)),
              Text(
                'أذكار تكتبها بنفسك',
                style: AppText.body(14, 24, palette.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
