import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_buttons.dart';

Future<bool> confirmDhikrDeletion(BuildContext context) async {
  final palette = context.palette;
  final confirmed = await showDialog<bool>(
    context: context,
    barrierColor: palette.scrim,
    builder: (context) => AlertDialog(
      backgroundColor: palette.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        'هل ترغب في حذف الذِكِر؟',
        style: AppText.display(20, 32, palette.text),
      ),
      actions: [
        PlainTextButton('إلغاء', onPressed: () => Navigator.pop(context)),
        PlainTextButton(
          'حذف',
          color: palette.accent,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
