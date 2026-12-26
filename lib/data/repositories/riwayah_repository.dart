import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:quran_library/quran.dart' as ql;

import '../../domain/models/playback.dart';
import '../../domain/models/riwayah.dart';
import '../services/network_status.dart';
import 'quran_repository.dart';

/// اختيار رواية المصحف، وتنزيل ملفاتها إن لم تكن مضمّنة في التطبيق.
class RiwayahRepository extends ChangeNotifier {
  RiwayahRepository(
    this._quran, {
    NetworkStatus network = const NetworkStatus(),
  }) : _network = network {
    _quran
      ..addListener(notifyListeners)
      ..whenReady(_attach);
  }

  final QuranRepository _quran;
  final NetworkStatus _network;

  final _sizes = <Riwayah, int>{};
  int _request = 0;

  ql.QuranCtrl get _controller => ql.QuranCtrl.instance;
  ql.QuranState get _state => _controller.state;

  Future<void> _attach() async {
    everAll(
      [
        _state.downloadingRecitation,
        _state.recitationDownloadProgress,
        _state.downloadedRecitations,
      ],
      (_) => notifyListeners(),
    );
    for (final riwayah in Riwayah.values) {
      if (riwayah.isHafs) continue;
      _sizes[riwayah] = await ql.RiwayahFilesService.sizeOf(riwayah.inLibrary);
    }
    notifyListeners();
  }

  Riwayah get current => _quran.riwayah;

  bool isStored(Riwayah riwayah) =>
      riwayah.isHafs ||
      (_quran.isReady &&
          _state.downloadedRecitations.contains(riwayah.inLibrary));

  /// حجم التنزيل بالبايت، أو null قبل معرفته.
  int? sizeOf(Riwayah riwayah) => _sizes[riwayah];

  /// الرواية التي تُنزَّل الآن، أو null.
  Riwayah? get downloading =>
      _quran.isReady ? _state.downloadingRecitation.value?.riwayah : null;

  double get downloadFraction =>
      _state.recitationDownloadProgress.value.clamp(0, 1);

  /// يعرض الرواية، وينزّلها أولاً إن لم تكن على الجهاز.
  Future<MediaOutcome> select(Riwayah riwayah) async {
    if (!_quran.isReady) return MediaOutcome.failed;
    final request = ++_request;
    if (!isStored(riwayah)) {
      if (downloading != null) return MediaOutcome.failed;
      if (!_network.isOnline) return MediaOutcome.offline;
      if (!await _controller.downloadRecitation(riwayah.inLibrary)) {
        return _controller.isRecitationDownloadCancelled
            ? MediaOutcome.done
            : MediaOutcome.failed;
      }
      // اختار القارئ رواية أخرى أثناء التنزيل.
      if (request != _request) return MediaOutcome.done;
    }
    await _controller.selectRecitation(riwayah.inLibrary);
    return current == riwayah || request != _request
        ? MediaOutcome.done
        : MediaOutcome.failed;
  }

  void cancelDownload() => _controller.cancelRecitationDownload();

  Future<void> delete(Riwayah riwayah) =>
      _controller.deleteRecitation(riwayah.inLibrary);
}
