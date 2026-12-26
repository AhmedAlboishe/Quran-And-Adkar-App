import 'package:get/get.dart';

import '../../../../data/repositories/auto_scroll_repository.dart';

class AutoScrollViewModel extends GetxController {
  AutoScrollViewModel(this._scroll);

  static const maxPages = 100;

  final AutoScrollRepository _scroll;

  @override
  void onInit() {
    super.onInit();
    _scroll.addListener(update);
  }

  @override
  void onClose() {
    _scroll.removeListener(update);
    super.onClose();
  }

  double get speed => _scroll.speed
      .clamp(AutoScrollRepository.minSpeed, AutoScrollRepository.maxSpeed);
  ScrollStop get stop => _scroll.stop;
  int get pageCount => _scroll.pageCount;

  void setSpeed(double value) => _scroll.setSpeed(value);
  void setStop(ScrollStop value) => _scroll.setStop(value);
  void stepPages(int by) =>
      _scroll.setPageCount((pageCount + by).clamp(1, maxPages));
  void resume() => _scroll.togglePause();
  void close() => _scroll.close();
}
