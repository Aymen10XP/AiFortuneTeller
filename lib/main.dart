import 'package:flutter/material.dart';

import 'ai_service.dart';

void main() {
  runApp(const FortuneTellerApp());
}

class FortuneTellerApp extends StatelessWidget {
  const FortuneTellerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Fortune Teller',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB66AFF),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF10091F),
      ),
      home: const FortuneTellerPage(),
    );
  }
}

class FortuneTellerPage extends StatefulWidget {
  const FortuneTellerPage({super.key});

  @override
  State<FortuneTellerPage> createState() => _FortuneTellerPageState();
}

class _FortuneTellerPageState extends State<FortuneTellerPage>
    with TickerProviderStateMixin {
  final AIService _service = AIService();
  String _selectedLanguage = 'English';
  String _fortune = '';
  bool _isLoading = false;
  bool _showFortune = false;
  late final AnimationController _orbController;
  late final AnimationController _glowController;

  static const languages = ['English', 'Français', 'Español', 'العربية'];

  @override
  void initState() {
    super.initState();
    _orbController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    );
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
  }

  @override
  void dispose() {
    _orbController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  Future<void> _predict() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _showFortune = false;
    });
    _orbController.repeat(reverse: true);
    _glowController.repeat(reverse: true);

    final result = await _service.getFortune(_selectedLanguage);
    if (!mounted) return;

    setState(() {
      _fortune = result;
      _isLoading = false;
      _showFortune = true;
    });
    _orbController.stop();
    _glowController.stop();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF100821), Color(0xFF28134D), Color(0xFF090515)],
            stops: [0, 0.55, 1],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final orbSize = (constraints.maxWidth * 0.58).clamp(220.0, 330.0);
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 42,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildTitle(),
                      const SizedBox(height: 10),
                      _buildOrb(orbSize),
                      const SizedBox(height: 12),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 600),
                        switchInCurve: Curves.easeOutBack,
                        child: _showFortune
                            ? ConstrainedBox(
                                key: ValueKey(_fortune),
                                constraints: const BoxConstraints(
                                  minHeight: 76,
                                  maxWidth: 520,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: Text(
                                    _fortune,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 19,
                                      height: 1.35,
                                      fontWeight: FontWeight.w500,
                                      shadows: [
                                        Shadow(
                                          color: Color(0x993D91FF),
                                          blurRadius: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                            : const SizedBox(height: 76),
                      ),
                      const SizedBox(height: 8),
                      _buildLanguageSelector(size.width),
                      const SizedBox(height: 18),
                      _buildPredictButton(),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.auto_awesome, color: Color(0xFFDDA1FF), size: 24),
        SizedBox(width: 10),
        Text(
          'AI Fortune Teller',
          style: TextStyle(
            color: Colors.white,
            fontSize: 25,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildOrb(double size) {
    return AnimatedBuilder(
      animation: Listenable.merge([_orbController, _glowController]),
      builder: (context, child) {
        final pulse = _isLoading
            ? 1 + (_orbController.value * 0.055)
            : 1 + (0.012 * (1 + _glowController.value));
        final glow = _isLoading ? 42.0 : 26.0;

        return Transform.scale(
          scale: pulse,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF9D5FFF).withValues(alpha: 0.48),
                  blurRadius: glow,
                  spreadRadius: _isLoading ? 7 : 2,
                ),
                const BoxShadow(
                  color: Color(0x5C315EFF),
                  blurRadius: 34,
                  offset: Offset(14, 18),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: Alignment(-0.28, -0.34),
                      radius: 0.78,
                      colors: [
                        Color(0xFFA8DDFB),
                        Color(0xFF718BC9),
                        Color(0xFF51459A),
                        Color(0xFF241344),
                        Color(0xFF12091F),
                      ],
                      stops: [0, 0.16, 0.48, 0.78, 1],
                    ),
                  ),
                ),
                Positioned(
                  left: size * 0.18,
                  top: size * 0.13,
                  child: Container(
                    width: size * 0.24,
                    height: size * 0.14,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.92),
                          Colors.white.withValues(alpha: 0.12),
                        ],
                      ),
                    ),
                  ),
                ),
                if (_isLoading)
                  const SizedBox(
                    width: 44,
                    height: 44,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: Color(0xFFE4C7FF),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLanguageSelector(double width) {
    final selectorWidth = (width - 40).clamp(300.0, 520.0);

    return Container(
      width: selectorWidth,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: languages.map((language) {
          final selected = language == _selectedLanguage;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedLanguage = language;
                  _showFortune = false;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: selected
                      ? const LinearGradient(
                          colors: [Color(0xFFB55CF7), Color(0xFF6857C9)],
                        )
                      : null,
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: const Color(0xFFA15BF2)
                                .withValues(alpha: 0.35),
                            blurRadius: 12,
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  language,
                  style: TextStyle(
                    color: selected ? Colors.white : Colors.white60,
                    fontSize: width < 360 ? 12 : 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPredictButton() {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            colors: [Color(0xFFDA62D8), Color(0xFFA85FEA), Color(0xFF4B82D9)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF9D57DA).withValues(alpha: 0.36),
              blurRadius: 22,
              offset: const Offset(0, 9),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: _isLoading ? null : _predict,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.auto_fix_high_rounded, size: 24),
              const SizedBox(width: 10),
              Text(
                _isLoading ? 'Reading the stars...' : 'Predict My Future',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
