import 'package:get/get.dart';

import '../../../../domain/models/ayah.dart';
import '../../../../domain/models/word_info.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/controls.dart';
import '../../../core/widgets/page_layout.dart';
import '../view_models/words_view_model.dart';
import 'annotated_view.dart';

Future<void> showWords(BuildContext context, Ayah ayah) => showAppSheet(
      context,
      heightFactor: .88,
      builder: (context) => GetBuilder(
        init: WordsViewModel(Get.find(), ayah: ayah),
        global: false,
        builder: (model) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetTitle('كلمات ${ayah.title}'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: AppTabs(
                labels: [for (final topic in WordTopic.values) topic.label],
                selected: model.topic.index,
                onSelected: (index) => model.openTopic(WordTopic.values[index]),
              ),
            ),
            Expanded(child: _Words(model)),
          ],
        ),
      ),
    );

class _Words extends StatelessWidget {
  const _Words(this.model);

  final WordsViewModel model;

  @override
  Widget build(BuildContext context) {
    if (model.download case final fraction?) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: DownloadProgress(
          label: 'يُنزَّل باب «${model.topic.label}»',
          value: fraction == 0 ? null : fraction,
        ),
      );
    }
    if (!model.isStored) {
      return SingleChildScrollView(
        child: EmptyNote(
          'باب «${model.topic.label}» لكلمات القرآن يُنزَّل مرة واحدة، '
          'ثم يعمل دون إنترنت.',
          action: PrimaryButton(
            'تنزيل',
            onPressed: () async {
              final outcome = await model.downloadTopic();
              if (context.mounted) showOutcome(context, outcome);
            },
          ),
        ),
      );
    }
    if (model.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final items = model.items;
    if (items.isEmpty) {
      return EmptyNote(
        'لا يوجد في باب «${model.topic.label}» بيان لكلمات هذه الآية.',
      );
    }
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final (number, word) = items[index];
        return _WordEntry(
          word: word,
          isPlaying: model.playingWord == number,
          onPlay: () async {
            final outcome = await model.pronounce(number);
            if (context.mounted) showOutcome(context, outcome);
          },
        );
      },
    );
  }
}

class _WordEntry extends StatelessWidget {
  const _WordEntry({
    required this.word,
    required this.isPlaying,
    required this.onPlay,
  });

  final WordInfo word;
  final bool isPlaying;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.hairline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  word.word,
                  style: AppText.quran(24, 44, palette.accent),
                ),
              ),
              AppIconButton(
                isPlaying ? AppIcons.stop : AppIcons.play,
                tooltip: isPlaying ? 'إيقاف' : 'نطق الكلمة',
                size: 16,
                color: palette.accent,
                onPressed: onPlay,
              ),
            ],
          ),
          AnnotatedView(word.content, fontSize: 18),
        ],
      ),
    );
  }
}
