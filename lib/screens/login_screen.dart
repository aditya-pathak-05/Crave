import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/store_controller.dart';
import '../models/store_models.dart';
import '../theme/app_theme.dart';
import '../widgets/flowing_water_background.dart';
import '../widgets/playful_mascot_eyes.dart';

/// Frosted-glass Campus Safal Account screen with a 60fps flowing water/wind
/// background, two high-sensitivity cartoon blue eyeballs, and persistent Auth.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.initialIsSignUp = false,
  });

  final bool initialIsSignUp;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  late bool _isSignUp;
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  bool _isWorried = false;
  int _shakeTrigger = 0;
  String? _authError;
  Offset _pointerNormalized = Offset.zero;
  Timer? _worryResetTimer;

  @override
  void initState() {
    super.initState();
    _isSignUp = widget.initialIsSignUp;
    _nameController.addListener(_onFieldChanged);
    _emailController.addListener(_onFieldChanged);
    _passwordController.addListener(_onFieldChanged);
    _nameFocus.addListener(_onFocusChanged);
    _emailFocus.addListener(_onFocusChanged);
    _passwordFocus.addListener(_onFocusChanged);
  }

  void _onFieldChanged() {
    if (!mounted) return;
    setState(() {
      if (_authError != null) _authError = null;
      if (_isWorried) _isWorried = false;
    });
  }

  void _onFocusChanged() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    _worryResetTimer?.cancel();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _triggerWorriedShake() {
    _worryResetTimer?.cancel();
    setState(() {
      _isWorried = true;
      _shakeTrigger += 1;
    });
    _worryResetTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _isWorried = false);
    });
  }

  void _switchMode(bool signUp) {
    if (_isSignUp == signUp || _isSubmitting) return;
    HapticFeedback.lightImpact();
    setState(() {
      _isSignUp = signUp;
      _authError = null;
      _isWorried = false;
    });
    _formKey.currentState?.reset();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    HapticFeedback.lightImpact();
    if (!_formKey.currentState!.validate()) {
      _triggerWorriedShake();
      return;
    }

    setState(() {
      _isSubmitting = true;
      _authError = null;
    });

    try {
      final controller = StoreScope.read(context);
      await Future<void>.delayed(const Duration(milliseconds: 220));
      if (!mounted) return;

      final String? error;
      if (_isSignUp) {
        error = await controller.registerAccount(
          name: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
        );
      } else {
        error = await controller.loginAccount(
          email: _emailController.text,
          password: _passwordController.text,
        );
      }

      if (!mounted) return;
      if (error != null) {
        setState(() => _authError = error);
        _triggerWorriedShake();
        return;
      }

      final displayName = controller.currentUser?.firstName ?? 'Student';
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              _isSignUp
                  ? 'Account created! Welcome, $displayName'
                  : 'Welcome back, $displayName',
            ),
          ),
        );
      Navigator.of(context).pop();
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  MascotEmotion _resolveEmotion() {
    if (_isWorried || _authError != null) {
      return MascotEmotion.worried;
    }
    if (!_obscurePassword &&
        (_passwordFocus.hasFocus || _passwordController.text.isNotEmpty)) {
      return MascotEmotion.peeking;
    }
    if (_passwordFocus.hasFocus) {
      return MascotEmotion.shy;
    }
    final emailValid = AuthValidators.isValidNsutEmail(_emailController.text);
    final strength =
        AuthValidators.evaluatePasswordStrength(_passwordController.text);
    if (emailValid || (_isSignUp && strength == PasswordStrength.strong)) {
      return MascotEmotion.happy;
    }
    if (_nameFocus.hasFocus || _emailFocus.hasFocus) {
      return MascotEmotion.focused;
    }
    return MascotEmotion.curious;
  }

  double _resolveTypingShiftX() {
    if (_nameFocus.hasFocus) {
      final len = _nameController.text.length.clamp(0, 26);
      return (len / 26.0) * 1.1 - 0.55;
    }
    if (_emailFocus.hasFocus) {
      final len = _emailController.text.length.clamp(0, 34);
      return (len / 34.0) * 1.2 - 0.6;
    }
    return 0.0;
  }

  void _updatePointer(Offset globalPosition, Size viewportSize) {
    if (viewportSize.width <= 0 || viewportSize.height <= 0) return;
    final nx = ((globalPosition.dx / viewportSize.width) - 0.5) * 2.0;
    final ny = ((globalPosition.dy / viewportSize.height) - 0.5) * 2.0;
    setState(() {
      _pointerNormalized = Offset(nx.clamp(-1.0, 1.0), ny.clamp(-1.0, 1.0));
    });
  }

  @override
  Widget build(BuildContext context) {
    final emotion = _resolveEmotion();
    final typingShiftX = _resolveTypingShiftX();
    final screenSize = MediaQuery.sizeOf(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Back to store',
        ),
        title: const Text('Campus Safal Account'),
      ),
      body: MouseRegion(
        onHover: (event) => _updatePointer(event.position, screenSize),
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (event) => _updatePointer(event.position, screenSize),
          onPointerMove: (event) => _updatePointer(event.position, screenSize),
          child: FlowingWaterWindBackground(
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 768;

                  if (isWide) {
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1020),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 28,
                            vertical: 20,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Center(
                                  child: _MascotStage(
                                    eyesWidth: 300,
                                    emotion: emotion,
                                    pointerNormalized: _pointerNormalized,
                                    typingShiftX: typingShiftX,
                                    shakeTrigger: _shakeTrigger,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 28),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 420),
                                child: SingleChildScrollView(
                                  child: _buildFrostedAuthCard(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _MascotStage(
                              eyesWidth: 160,
                              emotion: emotion,
                              pointerNormalized: _pointerNormalized,
                              typingShiftX: typingShiftX,
                              shakeTrigger: _shakeTrigger,
                              compact: true,
                            ),
                            const SizedBox(height: 12),
                            _buildFrostedAuthCard(),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFrostedAuthCard() {
    final nameValid = AuthValidators.isValidFullName(_nameController.text);
    final emailValid = AuthValidators.isValidNsutEmail(_emailController.text);
    final passwordValid =
        AuthValidators.isValidPassword(_passwordController.text);
    final strength =
        AuthValidators.evaluatePasswordStrength(_passwordController.text);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x160F172A),
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
          BoxShadow(
            color: Color(0x0A0F172A),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(218),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withAlpha(220),
                width: 1.2,
              ),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _AuthModeSlider(
                    isSignUp: _isSignUp,
                    onModeChanged: _switchMode,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    _isSignUp
                        ? 'Create Student Account'
                        : 'Sign In to Campus Safal',
                    style: AppTypography.heading(fontSize: 19),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isSignUp
                        ? 'Saves locally so you stay signed in across refreshes'
                        : 'Use your registered NSUT email & password',
                    style: AppTypography.body(fontSize: 12.5),
                  ),
                  const SizedBox(height: 18),
                  if (_authError != null) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentRedTint,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            size: 18,
                            color: AppColors.amulRed,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _authError!,
                              style: AppTypography.body(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.amulRed,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (_isSignUp) ...[
                    Text(
                      'Full Name',
                      style: AppTypography.heading(fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _nameController,
                      focusNode: _nameFocus,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: AuthValidators.validateFullName,
                      decoration: InputDecoration(
                        fillColor: const Color(0xFFF1F5F9),
                        hintText: 'e.g., Aarav Sharma',
                        prefixIcon: const Icon(
                          Icons.person_outline_rounded,
                          size: 20,
                          color: AppColors.textSecondary,
                        ),
                        suffixIcon: _AnimatedValidCheck(isValid: nameValid),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  Text(
                    'NSUT College Email',
                    style: AppTypography.heading(fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _emailController,
                    focusNode: _emailFocus,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: AuthValidators.validateNsutEmail,
                    decoration: InputDecoration(
                      fillColor: const Color(0xFFF1F5F9),
                      hintText: 'firstname.lastname.xy12@nsut.ac.in',
                      prefixIcon: const Icon(
                        Icons.alternate_email_rounded,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                      suffixIcon: _AnimatedValidCheck(isValid: emailValid),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Password',
                    style: AppTypography.heading(fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _passwordController,
                    focusNode: _passwordFocus,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: AuthValidators.validatePassword,
                    decoration: InputDecoration(
                      fillColor: const Color(0xFFF1F5F9),
                      hintText:
                          _isSignUp ? 'Minimum 6 characters' : 'Enter password',
                      prefixIcon: const Icon(
                        Icons.lock_outline_rounded,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (passwordValid)
                            const Padding(
                              padding: EdgeInsets.only(right: 2),
                              child: _AnimatedValidCheck(isValid: true),
                            ),
                          IconButton(
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 20,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_isSignUp) ...[
                    const SizedBox(height: 10),
                    _FourSegmentPasswordMeter(
                      password: _passwordController.text,
                      strength: strength,
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Text(_isSignUp ? 'Create Account' : 'Sign In'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Expanded(child: Divider(height: 1)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'or',
                          style: AppTypography.body(fontSize: 12.5),
                        ),
                      ),
                      const Expanded(child: Divider(height: 1)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(
                      Icons.flash_on_rounded,
                      size: 18,
                      color: AppColors.safalGreen,
                    ),
                    label: const Text('Continue as Guest'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MascotStage extends StatelessWidget {
  const _MascotStage({
    required this.eyesWidth,
    required this.emotion,
    required this.pointerNormalized,
    required this.typingShiftX,
    required this.shakeTrigger,
    this.compact = false,
  });

  final double eyesWidth;
  final MascotEmotion emotion;
  final Offset pointerNormalized;
  final double typingShiftX;
  final int shakeTrigger;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final statusLabel = switch (emotion) {
      MascotEmotion.curious => 'Move cursor or type to say hi',
      MascotEmotion.focused => 'Reading carefully...',
      MascotEmotion.happy => 'Looking great!',
      MascotEmotion.shy => 'Not looking at your password',
      MascotEmotion.peeking => 'Peeking just a little!',
      MascotEmotion.worried => 'Oops, check your details',
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PlayfulMascotEyes(
          width: eyesWidth,
          emotion: emotion,
          pointerNormalized: pointerNormalized,
          typingShiftX: typingShiftX,
          shakeTrigger: shakeTrigger,
        ),
        if (!compact) ...[
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Container(
              key: ValueKey<MascotEmotion>(emotion),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(200),
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                border: Border.all(color: Colors.white),
              ),
              child: Text(
                statusLabel,
                style: AppTypography.body(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkBlack,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _AuthModeSlider extends StatelessWidget {
  const _AuthModeSlider({
    required this.isSignUp,
    required this.onModeChanged,
  });

  final bool isSignUp;
  final ValueChanged<bool> onModeChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: isSignUp ? Alignment.centerRight : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1.0,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.inkBlack,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onModeChanged(false),
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 180),
                      style: AppTypography.heading(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: !isSignUp ? Colors.white : AppColors.inkBlack,
                      ),
                      child: const Text('Login'),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onModeChanged(true),
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 180),
                      style: AppTypography.heading(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: isSignUp ? Colors.white : AppColors.inkBlack,
                      ),
                      child: const Text('Sign Up'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AnimatedValidCheck extends StatelessWidget {
  const _AnimatedValidCheck({required this.isValid});

  final bool isValid;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      transitionBuilder: (child, anim) => ScaleTransition(
        scale: anim,
        child: FadeTransition(opacity: anim, child: child),
      ),
      child: isValid
          ? const Icon(
              Icons.check_circle_rounded,
              key: ValueKey<String>('valid'),
              size: 19,
              color: AppColors.safalGreen,
            )
          : const SizedBox(
              key: ValueKey<String>('empty'),
              width: 0,
              height: 0,
            ),
    );
  }
}

class _FourSegmentPasswordMeter extends StatelessWidget {
  const _FourSegmentPasswordMeter({
    required this.password,
    required this.strength,
  });

  final String password;
  final PasswordStrength strength;

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) {
      return const SizedBox.shrink();
    }

    final (int activeSegments, Color activeColor, String label) =
        switch (strength) {
      PasswordStrength.empty => (0, AppColors.hairline, ''),
      PasswordStrength.weak => (1, AppColors.amulRed, 'Weak password'),
      PasswordStrength.fair =>
        (password.length >= 8 ? 3 : 2, AppColors.amber, 'Fair password'),
      PasswordStrength.strong => (4, AppColors.safalGreen, 'Strong password'),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List<Widget>.generate(4, (index) {
            final filled = index < activeSegments;
            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 5,
                margin: EdgeInsets.only(right: index == 3 ? 0 : 6),
                decoration: BoxDecoration(
                  color: filled ? activeColor : const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: AppTypography.body(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: activeColor,
          ),
        ),
      ],
    );
  }
}
