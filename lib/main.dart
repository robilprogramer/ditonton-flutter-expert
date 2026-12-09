import 'dart:async';

import 'package:core/core.dart';
import 'package:ditonton/app.dart';
import 'package:ditonton/firebase_setup.dart';
import 'package:ditonton/injection.dart' as di;
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final analytics = await initializeFirebase();
  final httpClient = await SslPinning.createClient();
  di.init(httpClient: httpClient, analytics: analytics);

  runApp(const MyApp());
}
