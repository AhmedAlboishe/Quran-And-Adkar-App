import 'app/app.dart';
import 'app/bindings.dart';
import 'data/services/key_value_store.dart';
import 'ui/core/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await KeyValueStore.initialize();
  AppBindings().dependencies();
  runApp(const TadabburApp());
}
