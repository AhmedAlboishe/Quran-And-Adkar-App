import '../../../../domain/models/playback.dart';
import '../../../core/material.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/controls.dart';

/// يعيد ترتيب القارئ المختار، أو null.
Future<int?> showReciters(
  BuildContext context, {
  required List<Reciter> reciters,
  required int selected,
}) =>
    showAppSheet<int>(
      context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetTitle('القارئ'),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.fromLTRB(
                24,
                0,
                24,
                12 + MediaQuery.paddingOf(context).bottom,
              ),
              itemCount: reciters.length,
              itemBuilder: (context, index) => ChoiceRow(
                label: reciters[index].name,
                isSelected: reciters[index].index == selected,
                onTap: () => Navigator.pop(context, reciters[index].index),
              ),
            ),
          ),
        ],
      ),
    );
