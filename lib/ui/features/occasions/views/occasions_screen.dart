import 'package:get/get.dart';

import '../../../../domain/models/occasion.dart';
import '../../../../utils/arabic_text.dart';
import '../../../core/material.dart';
import '../../../core/ornaments/merlons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/page_layout.dart';
import '../view_models/occasions_view_model.dart';
import '../widgets/hijri_year_arches.dart';

class OccasionsScreen extends GetView<OccasionsViewModel> {
  const OccasionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return StatusBarStyle(
      background: Brightness.dark,
      child: Scaffold(
        body: ListView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom + 24,
          ),
          children: [
            _NextOccasion(
              occasion: controller.next,
              currentMonth: controller.currentMonth,
            ),
            for (final year in controller.years)
              if (year.occasions.isNotEmpty)
                _YearSection(
                  hijriYear: year.hijriYear,
                  occasions: year.occasions,
                ),
            Container(
              margin: context.pagePadding.copyWith(top: 8),
              padding: const EdgeInsets.only(top: 16),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: palette.hairline)),
              ),
              child: Text(
                'التواريخ بتقويم أم القرى، وقد تختلف يوماً بحسب رؤية الهلال',
                style: AppText.body(14, 24, palette.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _hijriDate(Occasion occasion) => '${occasion.kind.hijriDay.toArabic()} '
    '${hijriMonthNames[occasion.kind.hijriMonth - 1]}';

class _NextOccasion extends StatelessWidget {
  const _NextOccasion({required this.occasion, required this.currentMonth});

  final Occasion occasion;
  final int currentMonth;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final date = occasion.date;
    return ColoredBox(
      color: palette.header,
      child: Column(
        children: [
          Padding(
            padding: context.pagePadding.copyWith(
              top: MediaQuery.paddingOf(context).top + 4,
              bottom: 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppBackButton(color: palette.onHeader),
                ),
                Semantics(
                  header: true,
                  child: Text(
                    'المناسبات الإسلامية',
                    style: AppText.body(16, 24, palette.onHeaderMuted),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  spacing: 12,
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          occasion.kind.title,
                          style: AppText.display(40, 60, palette.onHeader),
                        ),
                      ),
                    ),
                    Text(
                      daysUntilPhrase(occasion.daysUntil),
                      style: AppText.display(24, 40, palette.onHeader),
                    ),
                  ],
                ),
                Text(
                  '${_hijriDate(occasion)} ${occasion.hijriYear.toArabic()}، '
                  '${date.arabicWeekday} ${date.arabicDate}',
                  style: AppText.body(14, 24, palette.onHeaderMuted),
                ),
                const SizedBox(height: 12),
                HijriYearArches(currentMonth: currentMonth),
              ],
            ),
          ),
          MerlonEdge(color: palette.background),
        ],
      ),
    );
  }
}

class _YearSection extends StatelessWidget {
  const _YearSection({required this.hijriYear, required this.occasions});

  final int hijriYear;
  final List<Occasion> occasions;

  @override
  Widget build(BuildContext context) => Padding(
        padding: context.pagePadding.copyWith(top: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                'سنة ${hijriYear.toArabic()}\u00A0هـ',
                style: AppText.body(15, 24, context.palette.textMuted),
              ),
            ),
            for (final occasion in occasions)
              _OccasionRow(
                occasion: occasion,
                isLast: occasion == occasions.last,
              ),
          ],
        ),
      );
}

class _OccasionRow extends StatelessWidget {
  const _OccasionRow({required this.occasion, required this.isLast});

  final Occasion occasion;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final muted = AppText.body(14, 24, palette.textMuted);
    final days = occasion.daysUntil;
    return Container(
      constraints: const BoxConstraints(minHeight: 80),
      decoration: BoxDecoration(
        border:
            isLast ? null : Border(bottom: BorderSide(color: palette.hairline)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  occasion.kind.title,
                  style: AppText.display(
                    20,
                    32,
                    occasion.isPast ? palette.textMuted : palette.text,
                  ),
                ),
                Text(
                  '${_hijriDate(occasion)}، ${occasion.date.arabicDate}',
                  style: muted,
                ),
              ],
            ),
          ),
          if (occasion.isPast)
            Text('مضت', style: muted)
          else if (days <= 2)
            Text(
              daysUntilPhrase(days),
              style: AppText.display(20, 32, palette.accent),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: 6,
              children: [
                Text(
                  days.toArabic(),
                  style: AppText.display(26, 36, palette.accent),
                ),
                Text(ArabicNoun.day.unitFor(days), style: muted),
              ],
            ),
        ],
      ),
    );
  }
}
