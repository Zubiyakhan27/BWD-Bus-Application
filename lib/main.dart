import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'data/transport_data.dart';
import 'screens/welcome_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Color(0xFFFFFDF8),
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  await AppState.instance.load();
  await DataRepository.load();
  runApp(const BwdBusApp());
}

class BwdBusApp extends StatelessWidget {
  const BwdBusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BWD Bus System',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const WelcomeScreen(),
      builder: (context, child) => _PhoneFrame(child: child!),
    );
  }
}

/// Set to false to let the app use the full window on a laptop.
const bool kShowPhoneFrameOnLaptop = true;

/// On laptop/desktop/web the app is shown in a phone-sized column so it looks
/// like it does on a phone. On a real phone it does nothing.
class _PhoneFrame extends StatelessWidget {
  const _PhoneFrame({required this.child});

  final Widget child;

  static const double _phoneWidth = 400;
  static const double _phoneMaxHeight = 860;

  @override
  Widget build(BuildContext context) {
    final isPhone = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    final media = MediaQuery.of(context);
    if (!kShowPhoneFrameOnLaptop || isPhone || media.size.width <= _phoneWidth + 40) {
      return child;
    }

    final height = media.size.height < _phoneMaxHeight + 40
        ? media.size.height - 24
        : _phoneMaxHeight;

    return ColoredBox(
      color: const Color(0xFFE9E2D6),
      child: Center(
        child: Container(
          width: _phoneWidth,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFF3E2723), width: 8),
            boxShadow: const [
              BoxShadow(color: Color(0x40000000), blurRadius: 30, offset: Offset(0, 12)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: MediaQuery(
              data: media.copyWith(
                size: Size(_phoneWidth - 16, height - 16),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
