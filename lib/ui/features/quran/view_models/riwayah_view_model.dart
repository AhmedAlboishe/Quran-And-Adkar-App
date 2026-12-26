import 'package:get/get.dart';

import '../../../../data/repositories/riwayah_repository.dart';
import '../../../../domain/models/playback.dart';
import '../../../../domain/models/riwayah.dart';

/// اختيار رواية المصحف وتنزيلها.
class RiwayahViewModel extends GetxController {
  RiwayahViewModel(this._riwayahs);

  final RiwayahRepository _riwayahs;

  Riwayah? _opening;

  @override
  void onInit() {
    super.onInit();
    _riwayahs.addListener(update);
  }

  @override
  void onClose() {
    _riwayahs.removeListener(update);
    super.onClose();
  }

  Riwayah get current => _riwayahs.current;
  Riwayah? get downloading => _riwayahs.downloading;
  double get downloadFraction => _riwayahs.downloadFraction;
  bool isStored(Riwayah riwayah) => _riwayahs.isStored(riwayah);

  /// الرواية التي تُفتح ملفاتها الآن، ويستغرق ذلك نحو ثانية.
  Riwayah? get opening => _opening;

  /// تُنزَّل رواية واحدة في كل مرة، ولا يمنع تنزيلها عرض ما على الجهاز.
  bool isSelectable(Riwayah riwayah) =>
      opening == null && (isStored(riwayah) || downloading == null);

  /// لا تُحذف الرواية المعروضة ولا المضمّنة في التطبيق.
  bool isRemovable(Riwayah riwayah) =>
      !riwayah.isHafs && riwayah != current && isStored(riwayah);

  /// حجم التنزيل بالميغابايت، أو null قبل معرفته.
  int? megabytesOf(Riwayah riwayah) => switch (_riwayahs.sizeOf(riwayah)) {
        final bytes? => (bytes / 1e6).round(),
        null => null,
      };

  Future<MediaOutcome> select(Riwayah riwayah) async {
    if (isStored(riwayah)) {
      _opening = riwayah;
      update();
    }
    final outcome = await _riwayahs.select(riwayah);
    _opening = null;
    if (!isClosed) update();
    return outcome;
  }

  void cancelDownload() => _riwayahs.cancelDownload();
  Future<void> delete(Riwayah riwayah) => _riwayahs.delete(riwayah);
}
