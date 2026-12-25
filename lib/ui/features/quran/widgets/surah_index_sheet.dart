import '../../../../domain/models/surah.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/page_layout.dart';
import 'surah_row.dart';

/// فهرس السور فوق صفحة القراءة. يعيد السورة المختارة أو null.
Future<Surah?> showSurahIndex(
  BuildContext context, {
  required List<Surah> surahs,
  required Surah current,
}) {
  final palette = context.palette;
  return showModalBottomSheet<Surah>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: palette.background,
    barrierColor: palette.scrim,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) => FractionallySizedBox(
      heightFactor: .88,
      child: _SurahIndex(surahs: surahs, current: current),
    ),
  );
}

class _SurahIndex extends StatefulWidget {
  const _SurahIndex({required this.surahs, required this.current});

  final List<Surah> surahs;
  final Surah current;

  @override
  State<_SurahIndex> createState() => _SurahIndexState();
}

class _SurahIndexState extends State<_SurahIndex> {
  late final _scroll = ScrollController(
    initialScrollOffset: (widget.current.number - 1) * SurahRow.height,
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: context.pagePadding.copyWith(top: 20, bottom: 12),
            child: Text(
              'الفهرس',
              style: AppText.display(22, 34, context.palette.text),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              itemExtent: SurahRow.height,
              itemCount: widget.surahs.length,
              itemBuilder: (context, index) => SurahRow(
                surah: widget.surahs[index],
                onTap: () => Navigator.pop(context, widget.surahs[index]),
              ),
            ),
          ),
        ],
      );
}
