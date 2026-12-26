import 'package:get/get.dart';

import '../../../../app/routes.dart';
import '../../../core/material.dart';
import '../../../core/ornaments/brand_mark.dart';
import '../../../core/ornaments/eight_point_star.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/page_layout.dart';
import '../../quran/widgets/riwayah_sheet.dart';
import '../view_models/settings_view_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GetBuilder<SettingsViewModel>(
      builder: (model) => StatusBarStyle(
        background: palette.brightness,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: context.pagePadding.copyWith(
                    top: MediaQuery.paddingOf(context).top + 16,
                    bottom: 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const PageTitle('الإعدادات'),
                      const SizedBox(height: 20),
                      Text(
                        'المظهر',
                        style: AppText.body(15, 24, palette.textMuted),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        spacing: 16,
                        children: [
                          _ThemePreview(
                            label: 'نهاري',
                            palette: AppPalette.day,
                            isSelected: !model.isDarkMode,
                            onTap: () => model.setDarkMode(false),
                          ),
                          _ThemePreview(
                            label: 'ليلي',
                            palette: AppPalette.night,
                            isSelected: model.isDarkMode,
                            onTap: () => model.setDarkMode(true),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      _PageRow(
                        title: 'رواية المصحف',
                        note: model.riwayah,
                        onTap: () => showRiwayahs(context),
                        isFirst: true,
                      ),
                      _PageRow(
                        title: 'المناسبات الإسلامية',
                        note: model.nextOccasion,
                        onTap: AppRoutes.openOccasions,
                      ),
                      _PageRow(
                        title: 'الملاحظات',
                        note: model.hasNewReply
                            ? 'وصلك ردّ جديد'
                            : 'اقترح أو أبلغ عن مشكلة',
                        onTap: AppRoutes.openFeedback,
                      ),
                      const SizedBox(height: 32),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          BrandLockup(
                            height: 32,
                            sunColor: palette.ochre,
                            bookColor: palette.accent,
                            wordColor: palette.text,
                          ),
                          Text(
                            'الإصدار ${model.version}',
                            style: AppText.body(14, 24, palette.textMuted),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// معاينة السمة بمشهدها نفسه.
class _ThemePreview extends StatelessWidget {
  const _ThemePreview({
    required this.label,
    required this.palette,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final AppPalette palette;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final current = context.palette;
    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Column(
            spacing: 12,
            children: [
              Container(
                height: 248,
                clipBehavior: Clip.antiAlias,
                foregroundDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? current.accent : current.hairline,
                    width: isSelected ? 3 : 1,
                  ),
                ),
                decoration:
                    BoxDecoration(borderRadius: BorderRadius.circular(12)),
                child: OverflowBox(
                  maxWidth: 260,
                  maxHeight: 400,
                  alignment: const Alignment(.5, .79),
                  child: Image.asset(
                    palette.sceneAsset,
                    width: 260,
                    height: 400,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(label, style: AppText.body(16, 24, current.text)),
                  StarIcon(
                    size: 22,
                    color: current.outline,
                    fill: isSelected ? current.ochre : null,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// سطر يفتح صفحة، ومقابل عنوانه خبر منها.
class _PageRow extends StatelessWidget {
  const _PageRow({
    required this.title,
    required this.note,
    required this.onTap,
    this.isFirst = false,
  });

  final String title;
  final String note;
  final VoidCallback onTap;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final line = BorderSide(color: palette.hairline);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            border: Border(top: isFirst ? line : BorderSide.none, bottom: line),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(title, style: AppText.display(20, 32, palette.text)),
              Text(note, style: AppText.body(14, 24, palette.accent)),
            ],
          ),
        ),
      ),
    );
  }
}
