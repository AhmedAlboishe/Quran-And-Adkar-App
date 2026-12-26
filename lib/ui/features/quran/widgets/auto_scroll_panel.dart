import 'package:get/get.dart';

import '../../../../data/repositories/auto_scroll_repository.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/controls.dart';
import '../view_models/auto_scroll_view_model.dart';

/// يظهر حين يتوقف التمرير: سرعته، واستئنافه، وإنهاؤه.
class AutoScrollPanel extends StatelessWidget {
  const AutoScrollPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = palette.onHeader;
    return GetBuilder<AutoScrollViewModel>(
      builder: (model) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'التمرير متوقف',
                    style: AppText.display(17, 44, color),
                  ),
                ),
                AppIconButton(
                  AppIcons.play,
                  tooltip: 'متابعة التمرير',
                  size: 24,
                  color: color,
                  onPressed: model.resume,
                ),
                AppIconButton(
                  AppIcons.close,
                  tooltip: 'إنهاء التمرير',
                  size: 15,
                  color: palette.onHeaderMuted,
                  onPressed: model.close,
                ),
              ],
            ),
            Row(
              children: [
                const SizedBox(width: 12),
                Text(
                  'السرعة',
                  style: AppText.body(14, 24, palette.onHeaderMuted),
                ),
                Expanded(
                  child: AppSlider(
                    value: model.speed,
                    min: AutoScrollRepository.minSpeed,
                    max: AutoScrollRepository.maxSpeed,
                    activeColor: palette.gold,
                    restColor: palette.archPast,
                    semanticsLabel: 'سرعة التمرير',
                    onChanged: model.setSpeed,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
