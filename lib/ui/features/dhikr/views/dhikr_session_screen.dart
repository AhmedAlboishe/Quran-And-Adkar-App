import 'package:get/get.dart';

import '../../../../domain/models/dhikr.dart';
import '../../../../utils/arabic_text.dart';
import '../../../core/material.dart';
import '../../../core/ornaments/merlons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/page_layout.dart';
import '../view_models/dhikr_session_view_model.dart';
import '../widgets/delete_dhikr_dialog.dart';
import '../widgets/dhikr_editor_sheet.dart';
import '../widgets/dhikr_summary.dart';
import '../widgets/dhikr_tile.dart';

class DhikrSessionScreen extends StatelessWidget {
  const DhikrSessionScreen({super.key});

  /// مدة بقاء ملخص القراءة قبل الخروج تلقائياً.
  static const _summaryDuration = Duration(milliseconds: 1800);

  Future<void> _leave(BuildContext context, DhikrSessionViewModel model) async {
    final navigator = Navigator.of(context);
    if (!model.showSummaryBeforeLeaving()) {
      navigator.pop();
      return;
    }
    final route = ModalRoute.of(context);
    await Future<void>.delayed(_summaryDuration);
    if (route?.isCurrent ?? false) navigator.pop();
  }

  Future<void> _add(BuildContext context, DhikrSessionViewModel model) async {
    final draft = await showDhikrEditor(context);
    if (draft == null) return;
    await model.add(text: draft.text, repetition: draft.repetition);
    if (context.mounted) showMessage(context, 'تم إضافة الذِكِر');
  }

  Future<void> _edit(
    BuildContext context,
    DhikrSessionViewModel model,
    Dhikr item,
  ) async {
    final draft = await showDhikrEditor(context, initial: item);
    if (draft == null) return;
    await model.edit(item, text: draft.text, repetition: draft.repetition);
    if (context.mounted) showMessage(context, 'تم تعديل الذِكِر');
  }

  Future<void> _delete(
    BuildContext context,
    DhikrSessionViewModel model,
    Dhikr item,
  ) async {
    if (!await confirmDhikrDeletion(context)) return;
    await model.delete(item);
    if (context.mounted) showMessage(context, 'تم حذف الذِكِر');
  }

  @override
  Widget build(BuildContext context) => GetBuilder<DhikrSessionViewModel>(
        builder: (model) => PopScope(
          canPop: model.sessionCount == 0 ||
              model.stage != DhikrSessionStage.reading,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _leave(context, model);
          },
          child: Scaffold(
            body: model.stage == DhikrSessionStage.reading
                ? _reading(context, model)
                : DhikrSummary(
                    category: model.category,
                    isCompleted: model.stage == DhikrSessionStage.completed,
                    sessionCount: model.sessionCount,
                    totalRead: model.totalRead,
                  ),
          ),
        ),
      );

  Widget _reading(BuildContext context, DhikrSessionViewModel model) {
    final items = model.visibleItems;
    return StatusBarStyle(
      background: context.palette.brightness,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _SessionHeader(
              model: model,
              onAdd: () => _add(context, model),
            ),
            Expanded(
              child: model.isEmpty
                  ? const _EmptyState()
                  : ListView.builder(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.paddingOf(context).bottom + 24,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return DhikrTile(
                          key: ValueKey(item.id),
                          dhikr: item,
                          count: model.countOf(item),
                          isEditing: model.isEditing,
                          onCount: () => model.count(item),
                          onEdit: () => _edit(context, model, item),
                          onDelete: () => _delete(context, model, item),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SessionHeader extends StatelessWidget {
  const _SessionHeader({required this.model, required this.onAdd});

  final DhikrSessionViewModel model;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: context.pagePadding.copyWith(top: 4, bottom: 16),
      decoration: BoxDecoration(
        border: model.isEmpty
            ? null
            : Border(bottom: BorderSide(color: palette.hairline)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const AppBackButton(),
              const Spacer(),
              Transform.translate(
                offset: const Offset(-8, 0),
                child: Row(
                  children: [
                    if (model.total > 0)
                      PlainTextButton(
                        model.isEditing ? 'تم' : 'تعديل',
                        onPressed: model.toggleEditing,
                      ),
                    PlainTextButton('إضافة', onPressed: onAdd),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: PageTitle(model.category.title)),
              if (model.total > 0)
                Text(
                  '${model.completed.toArabic()} من ${model.total.toArabic()}',
                  style: AppText.body(14, 24, palette.textMuted),
                ),
            ],
          ),
          if (model.total > 0) ...[
            const SizedBox(height: 12),
            // العدد القليل يجعل الشُّرفات عريضة مشوّهة، فلها عرض أقصى.
            LayoutBuilder(
              builder: (context, constraints) => Align(
                alignment: AlignmentDirectional.centerStart,
                child: SizedBox(
                  width: (model.total * 28.0).clamp(0, constraints.maxWidth),
                  child: MerlonProgress(
                    count: model.total,
                    reached: model.completed,
                    reachedColor: palette.accent,
                    restColor: palette.progressRest,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 72, 24, 0),
      child: Column(
        spacing: 4,
        children: [
          Text(
            'لم تضف أذكاراً بعد',
            textAlign: TextAlign.center,
            style: AppText.display(20, 32, palette.text),
          ),
          Text(
            'اكتب ذكراً تداوم عليه، وحدّد عدد مرّاته',
            textAlign: TextAlign.center,
            style: AppText.body(15, 27, palette.textMuted),
          ),
        ],
      ),
    );
  }
}
