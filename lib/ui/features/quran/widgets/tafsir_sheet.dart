import 'package:get/get.dart';

import '../../../../domain/models/ayah.dart';
import '../../../../domain/models/tafsir_book.dart';
import '../../../../utils/arabic_text.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/controls.dart';
import '../../../core/widgets/page_layout.dart';
import '../view_models/tafsir_view_model.dart';
import 'annotated_view.dart';

Future<void> showTafsir(BuildContext context, Ayah ayah) => showAppSheet(
      context,
      heightFactor: .92,
      builder: (context) => GetBuilder(
        init: TafsirViewModel(
          quran: Get.find(),
          tafsir: Get.find(),
          ayah: ayah,
        ),
        global: false,
        builder: _TafsirSheet.new,
      ),
    );

class _TafsirSheet extends StatelessWidget {
  const _TafsirSheet(this.model);

  final TafsirViewModel model;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(
          model.ayah.title,
          actions: [
            AppIconButton(
              AppIcons.next,
              tooltip: 'الآية السابقة',
              size: 18,
              color: palette.accent,
              onPressed: model.hasPrevious ? () => model.step(-1) : null,
            ),
            AppIconButton(
              AppIcons.previous,
              tooltip: 'الآية التالية',
              size: 18,
              color: palette.accent,
              onPressed: model.hasNext ? () => model.step(1) : null,
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: AppTabs(
            labels: [for (final tab in TafsirTab.values) tab.label],
            selected: model.tab.index,
            onSelected: (index) => model.openTab(TafsirTab.values[index]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: model.tab == TafsirTab.tafsir
                    ? Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: PlainTextButton(
                          model.book.fullName,
                          color: palette.accent,
                          onPressed: () => _showBooks(context, model),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              for (final (symbol, label, by, isEnabled) in [
                ('أ−', 'تصغير الخط', -2.0, model.canShrink),
                ('أ+', 'تكبير الخط', 2.0, model.canGrow),
              ])
                Tooltip(
                  message: label,
                  child: PlainTextButton(
                    symbol,
                    onPressed: isEnabled ? () => model.resize(by) : null,
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            key: ValueKey((model.ayah.id, model.tab)),
            padding: EdgeInsets.fromLTRB(
              24,
              4,
              24,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  model.ayah.text,
                  style: AppText.quran(24, 48, palette.text),
                ),
                const SizedBox(height: 16),
                _content(context),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _content(BuildContext context) {
    if (model.tab == TafsirTab.tajweed && !model.hasTajweedNotes) {
      return _TajweedDownload(model);
    }
    if (model.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return switch (model.text) {
      final text? => AnnotatedView(text, fontSize: model.fontSize),
      null => EmptyNote(
          model.tab == TafsirTab.tafsir
              ? 'لم يُفرد هذا الكتاب للآية كلاماً مستقلاً. '
                  'تجده غالباً مع الآية التي قبلها.'
              : 'لا يوجد بيان لأحكام هذه الآية.',
        ),
    };
  }
}

class _TajweedDownload extends StatelessWidget {
  const _TajweedDownload(this.model);

  final TafsirViewModel model;

  @override
  Widget build(BuildContext context) {
    if (model.tajweedDownload case final fraction?) {
      return DownloadProgress(
        label: 'تُنزَّل أحكام التجويد',
        value: fraction == 0 ? null : fraction,
      );
    }
    return EmptyNote(
      'بيان أحكام التجويد لكل آية يُنزَّل مرة واحدة، ثم يعمل دون إنترنت.',
      action: PrimaryButton(
        'تنزيل الأحكام',
        onPressed: () async {
          final outcome = await model.downloadTajweedNotes();
          if (context.mounted) showOutcome(context, outcome);
        },
      ),
    );
  }
}

Future<void> _showBooks(BuildContext context, TafsirViewModel model) =>
    showAppSheet(
      context,
      heightFactor: .88,
      builder: (context) => _BookList(model),
    );

class _BookList extends StatefulWidget {
  const _BookList(this.model);

  final TafsirViewModel model;

  @override
  State<_BookList> createState() => _BookListState();
}

class _BookListState extends State<_BookList> {
  late bool _showsTranslations = widget.model.book.isTranslation;
  late final VoidCallback _stopListening;

  @override
  void initState() {
    super.initState();
    _stopListening = widget.model.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _stopListening();
    super.dispose();
  }

  Future<void> _select(TafsirBook book) async {
    final outcome = await widget.model.selectBook(book);
    if (!mounted) return;
    if (outcome.isDone) {
      Navigator.pop(context);
    } else {
      showOutcome(context, outcome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = widget.model;
    final palette = context.palette;
    final books = [
      for (final book in model.books)
        if (book.isTranslation == _showsTranslations) book,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SheetTitle('كتب التفسير'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: AppTabs(
            labels: const ['التفاسير', 'الترجمات'],
            selected: _showsTranslations ? 1 : 0,
            onSelected: (index) =>
                setState(() => _showsTranslations = index == 1),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.fromLTRB(
              24,
              0,
              24,
              12 + MediaQuery.paddingOf(context).bottom,
            ),
            itemCount: books.length,
            itemBuilder: (context, index) {
              final book = books[index];
              final isDownloading = model.downloadingBook == book.index;
              return ChoiceRow(
                label: book.fullName,
                note: isDownloading
                    ? 'يُنزَّل '
                        '${(model.downloadFraction * 100).floor().toArabic()}٪'
                    : book.name == book.fullName
                        ? null
                        : book.name,
                isSelected: book.index == model.book.index,
                onTap: () => _select(book),
                trailing: isDownloading
                    ? const SizedBox.square(
                        dimension: 44,
                        child: Center(
                          child: SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      )
                    : book.isRemovable
                        ? AppIconButton(
                            AppIcons.delete,
                            tooltip: 'حذف من الجهاز',
                            size: 18,
                            color: palette.textMuted,
                            onPressed: () => model.deleteBook(book),
                          )
                        : book.isStored
                            ? null
                            : AppIconButton(
                                AppIcons.download,
                                tooltip: 'تنزيل',
                                size: 18,
                                color: palette.accent,
                                onPressed: () => _select(book),
                              ),
              );
            },
          ),
        ),
      ],
    );
  }
}
