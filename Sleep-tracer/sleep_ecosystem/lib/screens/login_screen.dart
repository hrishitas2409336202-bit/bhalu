import 'dart:math';
import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/app_state_provider.dart';
import '../widgets/gradient_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  late AnimationController _starController;
  late AnimationController _entryController;
  late AnimationController _logoPulseController;

  late Animation<double> _logoScale;
  late Animation<double> _logoGlow;

  // Staggered entry animations
  late Animation<Offset> _logoSlide;
  late Animation<double> _logoFade;
  late Animation<Offset> _titleSlide;
  late Animation<double> _titleFade;
  late Animation<Offset> _cardSlide;
  late Animation<double> _cardFade;
  late Animation<double> _footerFade;

  final List<_Star> _stars = [];
  final Random _rand = Random(42);

  @override
  void initState() {
    super.initState();

    // Generate stars
    for (int i = 0; i < 80; i++) {
      _stars.add(_Star(
        x: _rand.nextDouble(),
        y: _rand.nextDouble(),
        radius: _rand.nextDouble() * 1.4 + 0.3,
        opacity: _rand.nextDouble() * 0.6 + 0.1,
        twinkleSpeed: _rand.nextDouble() * 2 + 1,
        twinklePhase: _rand.nextDouble() * 2 * pi,
      ));
    }

    _starController = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    )..repeat();

    _logoPulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _logoScale = Tween<double>(begin: 0.92, end: 1.04).animate(
      CurvedAnimation(parent: _logoPulseController, curve: Curves.easeInOut),
    );
    _logoGlow = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _logoPulseController, curve: Curves.easeInOut),
    );

    _entryController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _logoSlide = Tween<Offset>(
      begin: const Offset(0, -0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOutCubic),
    ));
    _logoFade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    ));

    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.2, 0.55, curve: Curves.easeOutCubic),
    ));
    _titleFade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.2, 0.55, curve: Curves.easeOut),
    ));

    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.4, 0.8, curve: Curves.easeOutCubic),
    ));
    _cardFade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.4, 0.8, curve: Curves.easeOut),
    ));

    _footerFade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
    ));

    _entryController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _starController.dispose();
    _logoPulseController.dispose();
    _entryController.dispose();
    super.dispose();
  }

  void _login() {
    if (_formKey.currentState!.validate()) {
      context.read<AppStateProvider>().updateProfile(
            context.read<AppStateProvider>().profile.copyWith(name: 'Ritz'),
          );
      context.read<AppStateProvider>().logIn();
    }
  }

  void _showBiometricDialog() {
    final appState = context.read<AppStateProvider>();
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.85),
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            Timer(const Duration(milliseconds: 2200), () {
              if (!mounted) return;
              if (Navigator.canPop(dialogContext)) {
                Navigator.pop(dialogContext); 
                appState.updateProfile(
                  appState.profile.copyWith(name: 'Ritz'),
                );
                appState.logIn();
              }
            });

            return Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: AppTheme.glassDecorationWithGlow(AppTheme.brightCyan),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'BIOMETRIC SCAN',
                      style: AppTheme.labelBold.copyWith(color: AppTheme.brightCyan),
                    ),
                    const SizedBox(height: 24),
                    const Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 80,
                          height: 80,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: AppTheme.brightCyan,
                          ),
                        ),
                        Icon(
                          Icons.fingerprint_rounded,
                          color: AppTheme.brightCyan,
                          size: 48,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Scanning fingerprint...',
                      style: dialogContext.bodyMedium.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Place your finger on the sensor',
                      style: dialogContext.bodySmall,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _handleGoogleLogin() {
    final appState = context.read<AppStateProvider>();
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.75),
      barrierDismissible: false,
      builder: (dialogContext) {
        Timer(const Duration(milliseconds: 1500), () {
          if (!mounted) return;
          if (Navigator.canPop(dialogContext)) {
            Navigator.pop(dialogContext);
            appState.updateProfile(
              appState.profile.copyWith(name: 'Ritz'),
            );
            appState.logIn();
          }
        });

        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: AppTheme.glassDecorationWithGlow(AppTheme.royalBlue),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: AppTheme.royalBlue),
                const SizedBox(width: 20),
                Expanded(
                  child: Text(
                    'Signing in with Google...',
                    style: dialogContext.bodyMedium.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showForgotPasswordDialog() {
    final emailCtrl = TextEditingController();
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.8),
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: AppTheme.glassDecorationWithGlow(AppTheme.brightCyan),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'RESET PASSWORD',
                  style: AppTheme.labelBold.copyWith(color: AppTheme.brightCyan),
                ),
                const SizedBox(height: 12),
                Text(
                  'Enter your email address and we will send you a secure link to reset your password.',
                  style: context.bodySmall,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: emailCtrl,
                  style: const TextStyle(fontFamily: 'Tinos', color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.email_outlined, color: AppTheme.textMuted, size: 20),
                    hintText: 'Email address',
                    hintStyle: AppTheme.bodyMedium.copyWith(color: AppTheme.textMuted),
                    filled: true,
                    fillColor: const Color(0xFF0A0F1F).withOpacity(0.6),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      borderSide: const BorderSide(color: AppTheme.glassBorder, width: 1),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      borderSide: const BorderSide(color: AppTheme.royalBlue, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancel', style: TextStyle(color: context.textSecondary)),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Password reset link sent! ✉️'),
                            backgroundColor: AppTheme.success,
                          ),
                        );
                      },
                      child: const Text('Send Link'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // Animated starfield
          AnimatedBuilder(
            animation: _starController,
            builder: (context, _) {
              return CustomPaint(
                size: size,
                painter: _StarfieldPainter(
                  stars: _stars,
                  time: _starController.value * 2 * pi,
                ),
              );
            },
          ),
          // Ambient gradient blobs
          Positioned(
            top: -120,
            left: -80,
            child: _GlowBlob(
              color: AppTheme.royalBlue,
              size: isTablet ? 420 : 320,
              opacity: 0.18,
            ),
          ),
          Positioned(
            bottom: -60,
            right: -60,
            child: _GlowBlob(
              color: AppTheme.brightCyan,
              size: isTablet ? 340 : 260,
              opacity: 0.13,
            ),
          ),
          Positioned(
            top: size.height * 0.4,
            left: size.width * 0.6,
            child: _GlowBlob(
              color: AppTheme.purple,
              size: 180,
              opacity: 0.09,
            ),
          ),
          // Main content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? size.width * 0.2 : 24,
                  vertical: 32,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Animated Logo
                      FadeTransition(
                        opacity: _logoFade,
                        child: SlideTransition(
                          position: _logoSlide,
                          child: Center(
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Ambient glow behind logo (Static)
                                Container(
                                  width: 160,
                                  height: 160,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppTheme.royalBlue.withOpacity(0.22),
                                        blurRadius: 60,
                                        spreadRadius: 20,
                                      ),
                                      BoxShadow(
                                        color: AppTheme.brightCyan.withOpacity(0.10),
                                        blurRadius: 80,
                                        spreadRadius: 30,
                                      ),
                                    ],
                                  ),
                                ),
                                // Logo image with dark bg intact (Static)
                                Image.asset(
                                  'assets/images/ritz_logo.png',
                                  width: 200,
                                  height: 200,
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.high,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Title
                      FadeTransition(
                        opacity: _titleFade,
                        child: SlideTransition(
                          position: _titleSlide,
                          child: Column(
                            children: [
                              Text(
                                'Ritz Sleep',
                                style: AppTheme.displayLarge.copyWith(
                                  fontSize: 36,
                                  letterSpacing: -1.0,
                                  fontWeight: FontWeight.w800,
                                  foreground: Paint()
                                    ..shader = const LinearGradient(
                                      colors: [
                                        Colors.white,
                                        AppTheme.brightCyan,
                                      ],
                                    ).createShader(
                                        const Rect.fromLTWH(0, 0, 220, 50)),
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Your peak sleep health platform',
                                style: AppTheme.bodyMedium.copyWith(
                                  color: AppTheme.textSecondary,
                                  letterSpacing: 0.2,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 36),
                      // Login Card with real glassmorphism
                      FadeTransition(
                        opacity: _cardFade,
                        child: SlideTransition(
                          position: _cardSlide,
                          child: ClipRRect(
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusLg),
                            child: BackdropFilter(
                              filter:
                                  ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                              child: Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF111827)
                                      .withOpacity(0.6),
                                  borderRadius:
                                      BorderRadius.circular(AppTheme.radiusLg),
                                  border: Border.all(
                                    color: AppTheme.royalBlue.withOpacity(0.2),
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.royalBlue
                                          .withOpacity(0.08),
                                      blurRadius: 40,
                                      spreadRadius: -4,
                                    ),
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.3),
                                      blurRadius: 24,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    // Card header — centered
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Expanded(
                                          child: Container(
                                            height: 1,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  Colors.transparent,
                                                  AppTheme.royalBlue.withOpacity(0.5),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          'WELCOME BACK',
                                          style: AppTheme.labelBold.copyWith(
                                            color: AppTheme.royalBlue,
                                            fontSize: 13,
                                            letterSpacing: 2.5,
                                            fontFamily: 'serif',
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Container(
                                            height: 1,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  AppTheme.royalBlue.withOpacity(0.5),
                                                  Colors.transparent,
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 28),
                                    // Email Field
                                    _buildTextField(
                                      controller: _emailController,
                                      hint: 'Email address',
                                      icon: Icons.email_outlined,
                                      keyboardType:
                                          TextInputType.emailAddress,
                                      validator: (val) {
                                        if (val == null ||
                                            val.isEmpty ||
                                            !val.contains('@')) {
                                          return 'Please enter a valid email';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 14),
                                    // Password Field
                                    _buildTextField(
                                      controller: _passwordController,
                                      hint: 'Password',
                                      icon: Icons.lock_outline_rounded,
                                      obscure: _obscurePassword,
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          color: AppTheme.textMuted,
                                          size: 20,
                                        ),
                                        onPressed: () => setState(() =>
                                            _obscurePassword =
                                                !_obscurePassword),
                                      ),
                                      validator: (val) {
                                        if (val == null || val.length < 4) {
                                          return 'Password must be at least 4 characters';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 6),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        onPressed: () => _showForgotPasswordDialog(),
                                        style: TextButton.styleFrom(
                                            padding: EdgeInsets.zero),
                                        child: Text(
                                          'Forgot Password?',
                                          style: AppTheme.bodySmall.copyWith(
                                            color: AppTheme.brightCyan,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    // Sign In Button
                                    GradientButton(
                                      text: 'Sign In',
                                      onPressed: _login,
                                    ),
                                    const SizedBox(height: 20),
                                    // Divider
                                    Row(
                                      children: [
                                        Expanded(
                                            child: Divider(
                                                color: AppTheme.glassBorder)),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12),
                                          child: Text('or continue with',
                                              style: AppTheme.bodySmall),
                                        ),
                                        Expanded(
                                            child: Divider(
                                                color: AppTheme.glassBorder)),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    // Social buttons
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _SocialButton(
                                            icon: Icons.fingerprint_rounded,
                                            label: 'Biometric',
                                            color: AppTheme.brightCyan,
                                            onTap: () => _showBiometricDialog(),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: _SocialButton(
                                            icon: Icons.g_mobiledata_rounded,
                                            label: 'Google',
                                            color: AppTheme.royalBlue,
                                            onTap: () => _handleGoogleLogin(),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      // Footer
                      FadeTransition(
                        opacity: _footerFade,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Don't have an account? ",
                              style: AppTheme.bodyMedium
                                  .copyWith(color: AppTheme.textMuted),
                            ),
                            GestureDetector(
                              onTap: () {
                                context
                                    .read<AppStateProvider>()
                                    .updateProfile(context
                                        .read<AppStateProvider>()
                                        .profile
                                        .copyWith(name: 'Ritz'));
                                context.read<AppStateProvider>().logIn();
                              },
                              child: ShaderMask(
                                shaderCallback: (bounds) =>
                                    AppTheme.primaryGradient
                                        .createShader(bounds),
                                child: Text(
                                  'Sign Up',
                                  style: AppTheme.bodyLarge.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    bool obscure = false,
    Widget? suffixIcon,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: const TextStyle(
          fontFamily: 'Tinos', color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: AppTheme.textMuted, size: 20),
        suffixIcon: suffixIcon,
        hintText: hint,
        hintStyle: AppTheme.bodyMedium.copyWith(color: AppTheme.textMuted),
        filled: true,
        fillColor: const Color(0xFF0A0F1F).withOpacity(0.6),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          borderSide: const BorderSide(color: AppTheme.glassBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          borderSide:
              const BorderSide(color: AppTheme.royalBlue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          borderSide: const BorderSide(color: AppTheme.danger, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          borderSide: const BorderSide(color: AppTheme.danger, width: 1.5),
        ),
        errorStyle:
            AppTheme.bodySmall.copyWith(color: AppTheme.danger, fontSize: 11),
      ),
      validator: validator,
    );
  }
}

class _SocialButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SocialButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTheme.bodySmall
                  .copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlowBlob extends StatelessWidget {
  final Color color;
  final double size;
  final double opacity;

  const _GlowBlob(
      {required this.color, required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(opacity),
            blurRadius: size * 0.6,
            spreadRadius: size * 0.2,
          ),
        ],
      ),
    );
  }
}

class _Star {
  final double x;
  final double y;
  final double radius;
  final double opacity;
  final double twinkleSpeed;
  final double twinklePhase;

  _Star({
    required this.x,
    required this.y,
    required this.radius,
    required this.opacity,
    required this.twinkleSpeed,
    required this.twinklePhase,
  });
}

class _StarfieldPainter extends CustomPainter {
  final List<_Star> stars;
  final double time;

  _StarfieldPainter({required this.stars, required this.time});

  @override
  void paint(Canvas canvas, Size size) {
    for (final star in stars) {
      final twinkle =
          (sin(time * star.twinkleSpeed + star.twinklePhase) + 1) / 2;
      final alpha = (star.opacity * (0.4 + 0.6 * twinkle)).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = Colors.white.withOpacity(alpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, star.radius * 0.5);
      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height),
        star.radius * (0.8 + 0.4 * twinkle),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StarfieldPainter old) =>
      old.time != time;
}
