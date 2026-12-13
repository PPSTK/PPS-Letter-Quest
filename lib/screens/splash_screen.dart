import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../theme/pps_theme.dart';
import '../widgets/pps_mascot.dart';
import '../widgets/pps_widgets.dart';
import 'main_menu_screen.dart';

/// Screen 1: Fast, cheerful Splash Screen featuring the supplied PPS logo,
/// school tagline, and mascot before entering the Main Menu.
class SplashScreen extends StatefulWidget {
  final AppStateController state;
  final Duration delay;

  const SplashScreen({
    super.key,
    required this.state,
    this.delay = const Duration(milliseconds: 1600),
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _boot();
  }

  Future<void> _boot() async {
    if (!widget.state.isLoaded) {
      await widget.state.load();
    }
    await Future<void>.delayed(widget.delay);
    if (!mounted || _navigated) return;
    _navigated = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => MainMenuScreen(state: widget.state)),
    );
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [PpsTheme.maroon, PpsTheme.maroonDark],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _anim,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: PpsTheme.cream,
                      shape: BoxShape.circle,
                      border: Border.all(color: PpsTheme.goldBright, width: 4),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x44000000),
                          blurRadius: 20,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const PpsLogoWidget(size: 148),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'PPS LETTER QUEST',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: PpsTheme.goldBright,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'The Capital Letter Adventure',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: PpsTheme.white,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const PpsMascot(size: 86, mood: MascotMood.cheering),
                  const Spacer(),
                  const Text(
                    'Prism Premier School (PPS)',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: PpsTheme.goldSoft,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Revealing Every Child's Spectrum of Excellence",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                      color: PpsTheme.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
