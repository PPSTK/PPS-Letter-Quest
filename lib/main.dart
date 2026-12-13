import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/splash_screen.dart';
import 'services/storage_service.dart';
import 'theme/pps_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final state = AppStateController();
  await state.load();

  runApp(PpsLetterQuestApp(state: state));
}

/// Enables scrolling via touch, mouse drag, trackpad, and stylus on web & desktop,
/// and shows an interactive scrollbar when content extends beyond the viewport.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.unknown,
      };
}

class PpsLetterQuestApp extends StatelessWidget {
  final AppStateController state;

  const PpsLetterQuestApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PPS Letter Quest',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const AppScrollBehavior(),
      theme: PpsTheme.buildTheme(),
      home: SplashScreen(state: state),
    );
  }
}
