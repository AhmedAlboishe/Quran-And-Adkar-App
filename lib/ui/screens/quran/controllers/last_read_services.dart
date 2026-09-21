import 'package:get/get.dart';
import 'package:quran_library/quran.dart';

class QuranController extends GetxController {
  // final GetStorage _getStorage = GetStorage();
  final QuranLibrary quranLibrary = QuranLibrary();
  final QuranCtrl quranLibraryCtrl = QuranLibrary.quranCtrl;

  RxInt get lastPage => quranLibraryCtrl.lastPage.obs;

  void updateLastPageWidget() {
    update(['last_read']);
  }
  // Additional methods can be added as needed
}
