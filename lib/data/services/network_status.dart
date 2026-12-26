import 'package:connectivity_plus/connectivity_plus.dart';
// لا تصدّر المكتبة حالة الاتصال، وبها نعرف سبب امتناعها عن التشغيل.
// ignore: implementation_imports
import 'package:quran_library/src/service/internet_connection_controller.dart';

class NetworkStatus {
  const NetworkStatus();

  bool get isOnline => InternetConnectionController.instance.isConnected;

  /// يصدر كلما توفّرت شبكة.
  Stream<void> get connected => Connectivity()
      .onConnectivityChanged
      .where((networks) => !networks.contains(ConnectivityResult.none));
}
