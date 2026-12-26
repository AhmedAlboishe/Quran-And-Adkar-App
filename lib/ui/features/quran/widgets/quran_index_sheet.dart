import 'dart:async';

import 'package:get/get.dart';

import '../../../../domain/models/ayah.dart';
import '../../../../domain/models/ayah_mark.dart';
import '../../../../domain/models/reading_position.dart';
import '../../../../utils/arabic_text.dart';
import '../../../core/material.dart';
import '../../../core/ornaments/eight_point_star.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/controls.dart';
import '../view_models/quran_index_view_model.dart';
import 'ribbon_icon.dart';
import 'surah_row.dart';

/// موضع اختاره القارئ من الفهرس، ومعه الآية إن اختار آية بعينها.
typedef IndexChoice = ({int page, Ayah? ayah});

Future<IndexChoice?> showQuranIndex(BuildContext context) =>
    showAppSheet<IndexChoice>(
      context,
      heightFactor: .92,
      builder: (context) => GetBuilder(
        init: QuranIndexViewModel(Get.find()),
        global: false,
        builder: (model) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppTabs(
                labels: [for (final tab in QuranIndexTab.values) tab.label],
                selected: model.tab.index,
                onSelected: (index) =>
                    model.openTab(QuranIndexTab.values[index]),
              ),
            ),
            Expanded(
              child: switch (model.tab) {
                QuranIndexTab.surahs => _SurahList(model),
                QuranIndexTab.juzs => _JuzList(model),
                QuranIndexTab.search => _Search(model),
                QuranIndexTab.marks => _MarkList(model),
              },
            ),
          ],
        ),
      ),
    );

void _choose(BuildContext context, int page, [Ayah? ayah]) =>
    Navigator.pop<IndexChoice>(context, (page: page, ayah: ayah));

double _bottomInset(BuildContext context) =>
    MediaQuery.paddingOf(context).bottom +
    MediaQuery.viewInsetsOf(context).bottom +
    12;

class _SurahList extends StatefulWidget {
  const _SurahList(this.model);

  final QuranIndexViewModel model;

  @override
  State<_SurahList> createState() => _SurahListState();
}

class _SurahListState extends State<_SurahList> {
  late final _scroll = ScrollController(
    initialScrollOffset:
        (widget.model.position.surah.number - 1) * SurahRow.height,
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView.builder(
        controller: _scroll,
        padding: EdgeInsets.only(bottom: _bottomInset(context)),
        itemExtent: SurahRow.height,
        itemCount: widget.model.surahs.length,
        itemBuilder: (context, index) {
          final surah = widget.model.surahs[index];
          return SurahRow(
            surah: surah,
            gutter: 24,
            onTap: () => _choose(context, surah.startPage),
          );
        },
      );
}

class _JuzList extends StatelessWidget {
  const _JuzList(this.model);

  final QuranIndexViewModel model;

  @override
  Widget build(BuildContext context) => ListView(
        padding: EdgeInsets.only(bottom: _bottomInset(context)),
        children: [
          for (final start in model.juzs)
            _JuzRow(
              start: start,
              isCurrent: start.juz == model.position.juz,
            ),
        ],
      );
}

class _JuzRow extends StatelessWidget {
  const _JuzRow({required this.start, required this.isCurrent});

  final ReadingPosition start;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return _IndexRow(
      onTap: () => _choose(context, start.page),
      leading: StarIcon(
        size: 38,
        color: palette.outline,
        fill: isCurrent ? palette.selection : null,
        child: Text(
          start.juz.toArabic(),
          style: AppText.body(14, 20, palette.text),
        ),
      ),
      title: Text(
        'الجزء ${start.juz.toArabic()}',
        style: AppText.display(18, 28, palette.text),
      ),
      note: '${start.surah.name}، صفحة ${start.page.toArabic()}',
    );
  }
}

class _MarkList extends StatelessWidget {
  const _MarkList(this.model);

  final QuranIndexViewModel model;

  @override
  Widget build(BuildContext context) {
    final marks = model.marks;
    if (marks.isEmpty) {
      return const EmptyNote(
        'لم تضع علامة بعد. اضغط مطوّلاً على أي آية، ثم اختر لون العلامة.',
      );
    }
    return ListView(
      padding: EdgeInsets.only(bottom: _bottomInset(context)),
      children: [
        for (final mark in marks)
          _MarkRow(mark: mark, onRemove: () => model.removeMark(mark)),
      ],
    );
  }
}

class _MarkRow extends StatelessWidget {
  const _MarkRow({required this.mark, required this.onRemove});

  final AyahMark mark;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => _IndexRow(
        onTap: () => _choose(context, mark.ayah.page, mark.ayah),
        leading: Semantics(
          label: 'علامة ${mark.ribbon.label}',
          child: RibbonIcon(mark.ribbon),
        ),
        title: _AyahLine(mark.ayah.text),
        note: '${mark.ayah.title}، صفحة ${mark.ayah.page.toArabic()}',
        trailing: AppIconButton(
          AppIcons.delete,
          tooltip: 'حذف العلامة',
          size: 18,
          color: context.palette.textMuted,
          onPressed: onRemove,
        ),
      );
}

class _Search extends StatefulWidget {
  const _Search(this.model);

  final QuranIndexViewModel model;

  @override
  State<_Search> createState() => _SearchState();
}

class _SearchState extends State<_Search> {
  late final _text = TextEditingController(text: widget.model.query);
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _changed(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 250),
      () => widget.model.search(value),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final model = widget.model;
    final surahs = model.foundSurahs;
    final ayahs = model.foundAyahs;
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: color, width: width),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
          child: TextField(
            controller: _text,
            autofocus: model.query.isEmpty,
            textInputAction: TextInputAction.search,
            onChanged: _changed,
            onSubmitted: model.search,
            style: AppText.body(17, 26, palette.text),
            decoration: InputDecoration(
              hintText: 'كلمة من آية أو اسم سورة',
              hintStyle: AppText.body(16, 26, palette.textMuted),
              filled: true,
              fillColor: palette.field,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              enabledBorder: border(palette.textMuted),
              focusedBorder: border(palette.accent, 2),
              prefixIcon: Center(
                widthFactor: 1,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 14, end: 4),
                  child: AppIcon(
                    AppIcons.search,
                    size: 18,
                    color: palette.textMuted,
                  ),
                ),
              ),
              suffixIcon: model.query.isEmpty
                  ? null
                  : AppIconButton(
                      AppIcons.close,
                      tooltip: 'مسح',
                      size: 14,
                      color: palette.textMuted,
                      onPressed: () {
                        _text.clear();
                        model.search('');
                      },
                    ),
            ),
          ),
        ),
        Expanded(
          child: model.query.isNotEmpty && surahs.isEmpty && ayahs.isEmpty
              ? EmptyNote(
                  model.query.length < 2
                      ? 'اكتب حرفين على الأقل.'
                      : 'لا توجد آية أو سورة فيها «${model.query}». '
                          'جرّب كلمة أقصر.',
                )
              : ListView.builder(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.only(bottom: _bottomInset(context)),
                  itemCount: surahs.length + ayahs.length + 1,
                  itemBuilder: (context, index) {
                    if (index < surahs.length) {
                      final surah = surahs[index];
                      return SurahRow(
                        surah: surah,
                        gutter: 24,
                        onTap: () => _choose(context, surah.startPage),
                      );
                    }
                    if (index == surahs.length) {
                      return ayahs.isEmpty
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
                              child: Text(
                                ArabicNoun.ayah.count(ayahs.length),
                                style: AppText.body(14, 24, palette.textMuted),
                              ),
                            );
                    }
                    final ayah = ayahs[index - surahs.length - 1];
                    return _IndexRow(
                      onTap: () => _choose(context, ayah.page, ayah),
                      title: _AyahLine(ayah.text),
                      note: '${ayah.title}، صفحة ${ayah.page.toArabic()}',
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _AyahLine extends StatelessWidget {
  const _AyahLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppText.quran(20, 38, context.palette.text),
      );
}

class _IndexRow extends StatelessWidget {
  const _IndexRow({
    required this.title,
    required this.note,
    required this.onTap,
    this.leading,
    this.trailing,
  });

  final Widget title;
  final String note;
  final VoidCallback onTap;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: SurahRow.height),
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: palette.hairline)),
        ),
        child: Row(
          children: [
            if (leading case final leading?) ...[
              leading,
              const SizedBox(width: 16),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  title,
                  Text(
                    note,
                    style: AppText.body(14, 22, palette.textMuted),
                  ),
                ],
              ),
            ),
            if (trailing case final trailing?) trailing,
          ],
        ),
      ),
    );
  }
}
