import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../dhikr/views/dhikr_categories_screen.dart';
import '../../home/views/home_screen.dart';
import '../../listening/views/listening_screen.dart';
import '../../quran/views/surahs_screen.dart';
import '../../settings/views/settings_screen.dart';
import '../view_models/shell_view_model.dart';

class ShellScreen extends GetView<ShellViewModel> {
  const ShellScreen({super.key});

  static const _screens = {
    AppTab.today: HomeScreen(),
    AppTab.mushaf: SurahsScreen(),
    AppTab.listening: ListeningScreen(),
    AppTab.adhkar: DhikrCategoriesScreen(),
    AppTab.settings: SettingsScreen(),
  };

  @override
  Widget build(BuildContext context) => GetBuilder<ShellViewModel>(
        builder: (model) => Scaffold(
          body: IndexedStack(
            index: model.tab.index,
            children: [for (final tab in AppTab.values) _screens[tab]!],
          ),
          bottomNavigationBar: _BottomBar(
            selected: model.tab,
            onSelect: model.select,
          ),
        ),
      );
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.selected, required this.onSelect});

  final AppTab selected;
  final ValueChanged<AppTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.background,
        border: Border(top: BorderSide(color: palette.hairline)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 8),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: Row(
            children: [
              for (final tab in AppTab.values)
                Expanded(
                  child: _TabItem(
                    tab: tab,
                    isSelected: tab == selected,
                    onTap: () => onSelect(tab),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.tab,
    required this.isSelected,
    required this.onTap,
  });

  final AppTab tab;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color =
        isSelected ? context.palette.accent : context.palette.textMuted;
    return Semantics(
      selected: isSelected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 4,
            children: [
              SvgPicture.asset(
                'assets/nav/${tab.icon}.svg',
                width: 24,
                height: 24,
                colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
              ),
              Text(tab.label, style: AppText.body(13, 20, color)),
            ],
          ),
        ),
      ),
    );
  }
}
