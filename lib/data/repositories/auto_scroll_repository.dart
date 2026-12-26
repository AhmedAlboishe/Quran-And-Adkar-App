import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:quran_library/quran_library.dart' as ql;

import 'quran_repository.dart';

/// متى يتوقف التمرير التلقائي.
enum ScrollStop {
  manual('حين أوقفه', ql.AutoScrollStopCondition.manual),
  hizb('عند الحزب التالي', ql.AutoScrollStopCondition.nextHizb),
  juz('عند الجزء التالي', ql.AutoScrollStopCondition.nextJuz),
  pages('بعد عدد من الصفحات', ql.AutoScrollStopCondition.pageCount);

  const ScrollStop(this.label, this._condition);

  final String label;
  final ql.AutoScrollStopCondition _condition;
}

/// التمرير التلقائي لصفحات المصحف.
class AutoScrollRepository extends ChangeNotifier {
  AutoScrollRepository(this._quran) {
    _quran.whenReady(_attach);
  }

  static const minSpeed = .2;
  static const maxSpeed = 5.0;

  final QuranRepository _quran;
  bool _isAttached = false;

  ql.AutoScrollCtrl get _scroll => ql.AutoScrollCtrl.instance;

  void _attach() {
    _isAttached = true;
    final state = _scroll.state;
    // تُظهر المكتبة أدواتها عند كل تشغيل أو توقف، ولنا أدواتنا.
    ever(ql.QuranCtrl.instance.isShowControl, (isShown) {
      if (isShown) _hideLibraryControls();
    });
    everAll(
      [state.isActive, state.isPaused, state.speed, state.stopCondition],
      (_) => notifyListeners(),
    );
    ever(state.currentScrollPage, (page) {
      if (isActive) _quran.markRead(page);
    });
  }

  void _hideLibraryControls() {
    ql.QuranCtrl.instance
      ..isShowControl.value = false
      ..update(['isShowControl']);
  }

  bool get isActive => _isAttached && _scroll.state.isActive.value;
  bool get isPaused => _isAttached && _scroll.state.isPaused.value;

  int get page => _scroll.state.currentScrollPage.value;

  double get speed => _scroll.state.speed.value;

  void setSpeed(double value) => _scroll.updateSpeed(value);

  ScrollStop get stop => ScrollStop.values
      .firstWhere((s) => s._condition == _scroll.state.stopCondition.value);

  void setStop(ScrollStop value) =>
      _scroll.updateStopCondition(value._condition);

  int get pageCount => _scroll.state.targetPageCount.value;

  void setPageCount(int value) {
    _scroll.updateTargetPageCount(value);
    notifyListeners();
  }

  void start(int page) => _scroll.startAutoScroll(page);

  void togglePause() => _scroll.togglePause();

  void close() => _scroll.stopAutoScroll();
}
