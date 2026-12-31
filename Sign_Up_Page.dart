import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const CraveApp());
}

class CraveApp extends StatelessWidget {
  const CraveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crave Account',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFFF6FBF9),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF167C32),
          primary: const Color(0xFF167C32),
        ),
      ),
      home: const CraveAuthPage(initialIsSignUp: true),
    );
  }
}

class CraveAuthPage extends StatefulWidget {
  final bool initialIsSignUp;

  const CraveAuthPage({super.key, this.initialIsSignUp = true});

  @override
  State<CraveAuthPage> createState() => _CraveAuthPageState();
}

class _CraveAuthPageState extends State<CraveAuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _eyesKey = GlobalKey();

  late bool _isSignUp;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isPasswordFocused = false;
  bool _isPetting = false;
  bool _isSmugPet = false;
  bool _isSlapped = false;
  bool _isDizzy = false;
  bool _isLoading = false;

  Timer? _petHoverTimer;
  Timer? _smugPetTimer;
  Timer? _petStopTimer;
  Timer? _slapResetTimer;
  Timer? _tapPromptTimer;
  Timer? _dizzyResetTimer;
  Timer? _rotationResetTimer;
  bool _isActivelyHovering = false;
  bool _hasTappedOnce = false;

  // Rotation tracking for dizzy (chakkar) effect
  double? _lastAngle;
  double _accumulatedAngle = 0.0;

  // Cursor / typing tracking for the eyes
  Offset _lookTarget = Offset.zero; // normalized -1.0 to 1.0
  String _mascotHint = 'Tap to interact';

  // Form controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _passwordFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();

  String _selectedDropSpot = 'APJ Block';
  final List<String> _dropSpots = [
    'APJ Block',
    'Aryabhatta Hostel',
    'Block 4',
    'Block 5',
    'Block 6',
    'Girls Hostel',
    'Main Gate',
    'Ramanujan Hostel',
    'SAC (Student Activity Centre)',
    'Student Center (SC)',
  ];

  @override
  void initState() {
    super.initState();
    _isSignUp = widget.initialIsSignUp;

    _passwordFocus.addListener(_handlePasswordFocus);
    _confirmPasswordFocus.addListener(_handlePasswordFocus);

    _nameController.addListener(() => _trackTextLength(_nameController.text));
    _emailController.addListener(() => _trackTextLength(_emailController.text));
    _phoneController.addListener(() => _trackTextLength(_phoneController.text));
  }

  void _handlePasswordFocus() {
    _cancelPetTimers();
    _tapPromptTimer?.cancel();
    _dizzyResetTimer?.cancel();
    _resetRotationTracker();
    setState(() {
      _isPasswordFocused =
          _passwordFocus.hasFocus || _confirmPasswordFocus.hasFocus;
      if (_isPasswordFocused) {
        _isPetting = false;
        _isSmugPet = false;
        _isSlapped = false;
        _isDizzy = false;
        _mascotHint = 'No peeking at your password!';
      } else {
        _mascotHint = _hasTappedOnce ? 'Please pet!' : 'Tap to interact';
      }
    });
  }

  void _resetRotationTracker() {
    _lastAngle = null;
    _accumulatedAngle = 0.0;
    _rotationResetTimer?.cancel();
  }

  void _triggerDizzy() {
    _cancelPetTimers();
    _tapPromptTimer?.cancel();
    _dizzyResetTimer?.cancel();
    _resetRotationTracker();

    setState(() {
      _isPetting = false;
      _isSmugPet = false;
      _isSlapped = false;
      _isDizzy = true;
      _mascotHint = 'Whoa... chakkar aa gaye! 😵‍💫';
    });

    _dizzyResetTimer = Timer(const Duration(milliseconds: 3200), () {
      if (!mounted) return;
      setState(() {
        _isDizzy = false;
        _mascotHint = _isPasswordFocused
            ? 'No peeking at your password!'
            : (_hasTappedOnce ? 'Please pet!' : 'Tap to interact');
      });
    });
  }

  void _trackTextLength(String text) {
    if (_isPasswordFocused || _isPetting || _isSlapped || _isDizzy) return;
    final progress = (text.length / 26).clamp(0.0, 1.0);
    setState(() {
      _lookTarget = Offset(-0.6 + (progress * 1.4), 0.25);
      _mascotHint = text.isEmpty
          ? (_hasTappedOnce ? 'Please pet!' : 'Tap to interact')
          : 'Looking good, keep going!';
    });
  }

  void _handleGlobalHover(PointerEvent event) {
    if (_isPasswordFocused || _isPetting || _isSlapped || _isDizzy) return;

    final ctx = _eyesKey.currentContext;
    if (ctx == null) return;

    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    final eyesCenter = box.localToGlobal(box.size.center(Offset.zero));
    final delta = event.position - eyesCenter;

    final distance = delta.distance;
    if (distance < 0.001) return;

    final angle = math.atan2(delta.dy, delta.dx);
    final strength = (distance / 180).clamp(0.0, 1.0);

    // Track full circular rotations around the eyes center (3 full turns = 6 * pi)
    if (distance > 18) {
      if (_lastAngle != null) {
        double angleDiff = angle - _lastAngle!;
        // Wrap delta angle into [-pi, pi]
        if (angleDiff > math.pi) angleDiff -= 2 * math.pi;
        if (angleDiff < -math.pi) angleDiff += 2 * math.pi;

        _accumulatedAngle += angleDiff;
      }
      _lastAngle = angle;

      // Reset partial rotation if user stops spinning for 1.2s
      _rotationResetTimer?.cancel();
      _rotationResetTimer = Timer(const Duration(milliseconds: 1200), () {
        _lastAngle = null;
        _accumulatedAngle = 0.0;
      });

      if (_accumulatedAngle.abs() >= 3 * 2 * math.pi) {
        _triggerDizzy();
        return;
      }
    }

    setState(() {
      _lookTarget = Offset(
        math.cos(angle) * strength,
        math.sin(angle) * strength,
      );
    });
  }

  void _handleSingleTapInteract() {
    if (_isPasswordFocused || _isSlapped || _isDizzy) return;
    _tapPromptTimer?.cancel();

    setState(() {
      _hasTappedOnce = true;
      _mascotHint = 'Hii! 👋';
    });

    _tapPromptTimer = Timer(const Duration(milliseconds: 1100), () {
      if (!mounted ||
          _isPasswordFocused ||
          _isSlapped ||
          _isPetting ||
          _isDizzy) {
        return;
      }
      setState(() {
        _mascotHint = 'Please pet!';
      });
    });
  }

  void _cancelPetTimers() {
    _petHoverTimer?.cancel();
    _smugPetTimer?.cancel();
    _petStopTimer?.cancel();
    _isActivelyHovering = false;
  }

  void _handlePetHoverMove(PointerHoverEvent event) {
    if (_isPasswordFocused || _isSlapped || _isDizzy) return;

    // Sirf jab cursor actually move kare tabhi feel kare (stationary cursor ignore)
    if (event.delta.distance < 0.5) return;

    // Cursor move band hote hi 550ms baad reset (even if cursor is resting on eyes)
    _petStopTimer?.cancel();
    _petStopTimer = Timer(const Duration(milliseconds: 550), () {
      if (!mounted) return;
      _petHoverTimer?.cancel();
      _smugPetTimer?.cancel();
      _isActivelyHovering = false;
      if (_isPetting || _isSmugPet) {
        setState(() {
          _isPetting = false;
          _isSmugPet = false;
          _mascotHint = 'Please pet!';
        });
      }
    });

    if (_isPetting || _isSmugPet) return;

    if (!_isActivelyHovering) {
      _isActivelyHovering = true;
      _petHoverTimer?.cancel();
      _petHoverTimer = Timer(const Duration(seconds: 1), () {
        if (!mounted ||
            _isPasswordFocused ||
            _isSlapped ||
            _isDizzy ||
            !_isActivelyHovering) {
          return;
        }
        setState(() {
          _isPetting = true;
          _mascotHint = 'Hehe, that tickles!';
        });

        // 5 sec continuous moving-pet ke baad -- flat pill eyes with eyeball nudged down
        _smugPetTimer?.cancel();
        _smugPetTimer = Timer(const Duration(seconds: 5), () {
          if (!mounted ||
              _isPasswordFocused ||
              _isSlapped ||
              _isDizzy ||
              !_isPetting) {
            return;
          }
          setState(() {
            _isSmugPet = true;
            _mascotHint = 'Ahhhh... don\'t stop now 🤤';
          });
        });
      });
    }
  }

  void _handleDoubleTapSlap() {
    _cancelPetTimers();
    _slapResetTimer?.cancel();
    _tapPromptTimer?.cancel();
    _dizzyResetTimer?.cancel();
    _resetRotationTracker();

    setState(() {
      _isPetting = false;
      _isSmugPet = false;
      _isDizzy = false;
      _isSlapped = true;
      _mascotHint = 'OUCH!! Why would you do that?!';
    });

    _slapResetTimer = Timer(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      setState(() {
        _isSlapped = false;
        _mascotHint = _isPasswordFocused
            ? 'No peeking at your password!'
            : 'Okay, I forgive you.';
      });
    });
  }

  Future<void> _submitForm() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF0B1220),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text(
          _isSignUp
              ? 'Account created! Default drop: $_selectedDropSpot'
              : 'Welcome back to Crave!',
        ),
      ),
    );
  }

  @override
  void dispose() {
    _cancelPetTimers();
    _slapResetTimer?.cancel();
    _tapPromptTimer?.cancel();
    _dizzyResetTimer?.cancel();
    _rotationResetTimer?.cancel();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0B1220)),
          onPressed: () {
            if (Navigator.canPop(context)) Navigator.pop(context);
          },
        ),
        title: const Text(
          'Crave Account',
          style: TextStyle(
            color: Color(0xFF0B1220),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE8ECEF), height: 1),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 820;

          return Listener(
            behavior: HitTestBehavior.translucent,
            onPointerHover: _handleGlobalHover,
            onPointerMove: _handleGlobalHover,
            child: Stack(
              children: [
                const Positioned.fill(child: _WaveBackground()),
                SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: isWide ? 48 : 20,
                        vertical: isWide ? 32 : 20,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1020),
                        child: isWide
                            ? Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(child: _buildEyesSection()),
                                  const SizedBox(width: 48),
                                  SizedBox(width: 430, child: _buildAuthCard()),
                                ],
                              )
                            : Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _buildEyesSection(compact: true),
                                  const SizedBox(height: 20),
                                  ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(maxWidth: 460),
                                    child: _buildAuthCard(),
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
        },
      ),
    );
  }

  Widget _buildEyesSection({bool compact = false}) {
    final Color chipBg = _isSlapped
        ? const Color(0xFFFEE2E2)
        : (_isDizzy
            ? const Color(0xFFFEF3C7)
            : (_isPetting
                ? const Color(0xFFDCFCE7)
                : Colors.white.withOpacity(0.92)));

    final Color chipTextColor = _isSlapped
        ? const Color(0xFF991B1B)
        : (_isDizzy
            ? const Color(0xFF92400E)
            : (_isPetting ? const Color(0xFF166534) : const Color(0xFF1F2937)));

    final Border? chipBorder = _isSlapped
        ? Border.all(color: const Color(0xFFDC2626).withOpacity(0.35))
        : (_isDizzy
            ? Border.all(color: const Color(0xFFD97706).withOpacity(0.4))
            : (_isPetting
                ? Border.all(color: const Color(0xFF167C32).withOpacity(0.35))
                : null));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _handleSingleTapInteract,
          onDoubleTap: _handleDoubleTapSlap,
          child: MouseRegion(
            cursor: _isSlapped
                ? SystemMouseCursors.forbidden
                : SystemMouseCursors.grab,
            onHover: _handlePetHoverMove,
            onExit: (_) {
              _cancelPetTimers();
              if (!_isPetting && !_isSmugPet) return;
              setState(() {
                _isPetting = false;
                _isSmugPet = false;
                if (!_isSlapped && !_isDizzy) {
                  _mascotHint = _isPasswordFocused
                      ? 'No peeking at your password!'
                      : 'Please pet!';
                }
              });
            },
            // Extra vertical space so revolving stars above eyes never clip
            child: SizedBox(
              width: compact ? 270 : 300,
              height: compact ? 150 : 172,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: _InteractiveEyes(
                  key: _eyesKey,
                  lookTarget: _lookTarget,
                  closed: _isPasswordFocused,
                  isEnjoying: _isPetting,
                  isSmug: _isSmugPet,
                  isSlapped: _isSlapped,
                  isDizzy: _isDizzy,
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: compact ? 8 : 12),

        // Crave name badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF0B1220),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Text(
            'Crave',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 0.4,
            ),
          ),
        ),
        const SizedBox(height: 4),

        // welcomes you
        const Text(
          'welcomes you',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0F172A),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 10),

        // Dynamic tap-to-interact / hii / please pet / dizzy pill
        GestureDetector(
          onTap: _handleSingleTapInteract,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: chipBg,
              borderRadius: BorderRadius.circular(20),
              border: chipBorder,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0B1220).withOpacity(0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              _mascotHint,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: chipTextColor,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAuthCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0B1220).withOpacity(0.07),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildSegmentedToggle(),
            const SizedBox(height: 22),
            Text(
              _isSignUp ? 'Create Crave Account' : 'Sign In to Crave',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0B1220),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _isSignUp
                  ? 'Sign up with your NSUT email for fast drops & pickups'
                  : 'Use your registered NSUT email & password',
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 20),
            if (_isSignUp) ...[
              _buildFieldLabel('Full Name'),
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: _inputDecoration(
                  hint: 'Enter your full name',
                  icon: Icons.person_outline_rounded,
                ),
                validator: (val) {
                  if (!_isSignUp) return null;
                  if (val == null || val.trim().length < 2) {
                    return 'Enter your full name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
            ],
            _buildFieldLabel('NSUT College Email'),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: _inputDecoration(
                hint: 'firstname.lastname.xy12@nsut.ac.in',
                icon: Icons.alternate_email_rounded,
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Enter your NSUT email';
                }
                if (!val.trim().toLowerCase().endsWith('@nsut.ac.in')) {
                  return 'Please use a valid @nsut.ac.in email';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            if (_isSignUp) ...[
              _buildFieldLabel('Phone Number (for drop updates)'),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: _inputDecoration(
                  hint: '10-digit mobile number',
                  icon: Icons.phone_outlined,
                ),
                validator: (val) {
                  if (!_isSignUp) return null;
                  final digits = (val ?? '').replaceAll(RegExp(r'\D'), '');
                  if (digits.length != 10) {
                    return 'Enter a valid 10-digit phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              _buildFieldLabel('Default Drop Location'),
              DropdownButtonFormField<String>(
                isExpanded: true,
                value: _selectedDropSpot,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF6B7280),
                ),
                decoration: _inputDecoration(
                  hint: 'Select campus drop spot',
                  icon: Icons.location_on_outlined,
                ),
                items: _dropSpots
                    .map(
                      (spot) => DropdownMenuItem(
                        value: spot,
                        child: Text(
                          spot,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val == null) return;
                  setState(() => _selectedDropSpot = val);
                },
              ),
              const SizedBox(height: 14),
            ],
            _buildFieldLabel('Password'),
            TextFormField(
              controller: _passwordController,
              focusNode: _passwordFocus,
              obscureText: _obscurePassword,
              textInputAction:
                  _isSignUp ? TextInputAction.next : TextInputAction.done,
              decoration: _inputDecoration(
                hint: _isSignUp
                    ? 'Create a password (min 6 chars)'
                    : 'Enter password',
                icon: Icons.lock_outline_rounded,
                suffix: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                    color: const Color(0xFF6B7280),
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              validator: (val) {
                if (val == null || val.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
            if (_isSignUp) ...[
              const SizedBox(height: 14),
              _buildFieldLabel('Confirm Password'),
              TextFormField(
                controller: _confirmPasswordController,
                focusNode: _confirmPasswordFocus,
                obscureText: _obscureConfirmPassword,
                textInputAction: TextInputAction.done,
                decoration: _inputDecoration(
                  hint: 'Re-enter your password',
                  icon: Icons.lock_reset_rounded,
                  suffix: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                      color: const Color(0xFF6B7280),
                    ),
                    onPressed: () => setState(
                      () => _obscureConfirmPassword = !_obscureConfirmPassword,
                    ),
                  ),
                ),
                validator: (val) {
                  if (!_isSignUp) return null;
                  if (val != _passwordController.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),
            ],
            const SizedBox(height: 22),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF167C32),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _isSignUp ? 'Create Account' : 'Sign In',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(child: Divider(color: Color(0xFFE5E7EB))),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'or',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ),
                const Expanded(child: Divider(color: Color(0xFFE5E7EB))),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 46,
              child: OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      behavior: SnackBarBehavior.floating,
                      content: Text('Continuing as Guest...'),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.bolt_rounded,
                  color: Color(0xFF167C32),
                  size: 18,
                ),
                label: const Text(
                  'Continue as Guest',
                  style: TextStyle(
                    color: Color(0xFF0B1220),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFE5E7EB)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentedToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F5F7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildToggleTab('Login', !_isSignUp, () {
            setState(() => _isSignUp = false);
          }),
          _buildToggleTab('Sign Up', _isSignUp, () {
            setState(() => _isSignUp = true);
          }),
        ],
      ),
    );
  }

  Widget _buildToggleTab(String title, bool isSelected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF0B1220) : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isSelected ? Colors.white : const Color(0xFF0B1220),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1F2937),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13.5, color: Color(0xFF9CA3AF)),
      prefixIcon: Icon(icon, size: 19, color: const Color(0xFF6B7280)),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFF3F5F7),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: Color(0xFF167C32), width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.4),
      ),
    );
  }
}

/// Interactive floating eyes widget
class _InteractiveEyes extends StatefulWidget {
  final Offset lookTarget;
  final bool closed;
  final bool isEnjoying;
  final bool isSmug;
  final bool isSlapped;
  final bool isDizzy;

  const _InteractiveEyes({
    super.key,
    required this.lookTarget,
    required this.closed,
    required this.isEnjoying,
    required this.isSmug,
    required this.isSlapped,
    required this.isDizzy,
  });

  @override
  State<_InteractiveEyes> createState() => _InteractiveEyesState();
}

class _InteractiveEyesState extends State<_InteractiveEyes>
    with TickerProviderStateMixin {
  late final AnimationController _wiggleController;
  late final AnimationController _shakeController;
  late final AnimationController _dizzyController;

  @override
  void initState() {
    super.initState();
    _wiggleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 65),
    );
    _dizzyController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
  }

  @override
  void didUpdateWidget(covariant _InteractiveEyes oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isSlapped && !oldWidget.isSlapped) {
      _wiggleController.stop();
      _dizzyController.stop();
      _shakeController.repeat(reverse: true);
    } else if (!widget.isSlapped && oldWidget.isSlapped) {
      _shakeController.stop();
      _shakeController.animateTo(0, duration: const Duration(milliseconds: 100));
    }

    if (widget.isDizzy && !oldWidget.isDizzy) {
      _wiggleController.stop();
      _shakeController.stop();
      _dizzyController.repeat();
    } else if (!widget.isDizzy && oldWidget.isDizzy) {
      _dizzyController.stop();
      _dizzyController.reset();
    }

    if (widget.isEnjoying &&
        !oldWidget.isEnjoying &&
        !widget.isSlapped &&
        !widget.isDizzy) {
      _wiggleController.repeat(reverse: true);
    } else if (!widget.isEnjoying && oldWidget.isEnjoying) {
      _wiggleController.stop();
      _wiggleController.animateTo(0,
          duration: const Duration(milliseconds: 120));
    }
  }

  @override
  void dispose() {
    _wiggleController.dispose();
    _shakeController.dispose();
    _dizzyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _wiggleController,
        _shakeController,
        _dizzyController,
      ]),
      builder: (context, child) {
        final double spinAngle = _dizzyController.value * 2 * math.pi;

        // Both eyes move straight up-down together (no one-sided tilt)
        final double bounceY = widget.isEnjoying
            ? -(_wiggleController.value * 7.0)
            : (widget.isDizzy ? math.sin(spinAngle * 2) * 3.5 : 0.0);

        final double shakeX = widget.isSlapped
            ? (_shakeController.value - 0.5) * 20.0
            : (widget.isDizzy ? math.sin(spinAngle) * 5.0 : 0.0);
        final double shakeAngle = widget.isSlapped
            ? (_shakeController.value - 0.5) * 0.14
            : (widget.isDizzy ? math.sin(spinAngle) * 0.045 : 0.0);

        return SizedBox(
          width: 248,
          height: 156,
          child: Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              // Revolving stars orbiting above the eyes during dizzy mode
              if (widget.isDizzy)
                Positioned(
                  top: 2,
                  left: 0,
                  right: 0,
                  height: 44,
                  child: _RevolvingStars(progress: _dizzyController.value),
                ),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Transform.translate(
                  offset: Offset(shakeX, bounceY),
                  child: Transform.rotate(
                    angle: shakeAngle,
                    child: child,
                  ),
                ),
              ),
            ],
          ),
        );
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSingleEye(isLeft: true),
          const SizedBox(width: 24),
          _buildSingleEye(isLeft: false),
        ],
      ),
    );
  }

  Widget _buildSingleEye({required bool isLeft}) {
    final borderColor =
        widget.isSlapped ? const Color(0xFF991B1B) : const Color(0xFF0F172A);
    final bgColor =
        widget.isSlapped ? const Color(0xFFFFE4E6) : Colors.white;

    final BorderRadius eyeRadius =
        BorderRadius.circular(widget.isSmug ? 14 : 52);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      width: widget.isSmug ? 112 : 104,
      height: widget.closed ? 16 : (widget.isSmug ? 28 : 104), // Clean -- pill shape
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: eyeRadius,
        boxShadow: [
          BoxShadow(
            color: borderColor.withOpacity(0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      // Border on foregroundDecoration so eyeball stays cleanly inside the outline
      foregroundDecoration: BoxDecoration(
        borderRadius: eyeRadius,
        border: Border.all(color: borderColor, width: 4),
      ),
      clipBehavior: Clip.antiAlias,
      child: widget.closed
          ? const SizedBox.shrink()
          : widget.isSlapped
              ? Center(
                  child: Text(
                    isLeft ? '>' : '<',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF991B1B),
                    ),
                  ),
                )
              : widget.isDizzy
                  ? Center(
                      child: AnimatedBuilder(
                        animation: _dizzyController,
                        builder: (context, _) {
                          final double t = _dizzyController.value * 2 * math.pi;
                          final double dir = isLeft ? 1.0 : -1.0;
                          return Transform.translate(
                            offset: Offset(
                              math.cos(t * dir) * 14,
                              math.sin(t * dir) * 14,
                            ),
                            child: Transform.rotate(
                              angle: t * 2 * dir,
                              child: const Text(
                                '@',
                                style: TextStyle(
                                  fontSize: 46,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF1D4ED8),
                                  height: 1.0,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    )
                  : widget.isSmug
                      ? Align(
                          alignment: Alignment.topCenter,
                          child: Transform.translate(
                            offset: const Offset(0, -14), // Nudged slightly lower for better clarity
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    Color(0xFF3B82F6),
                                    Color(0xFF1D4ED8),
                                    Color(0xFF0B1220),
                                  ],
                                  stops: [0.25, 0.6, 1.0],
                                ),
                              ),
                              child: Align(
                                alignment: const Alignment(-0.35, -0.35),
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        )
                      : widget.isEnjoying
                          ? const Center(
                              child: Text(
                                '^',
                                style: TextStyle(
                                  fontSize: 54,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            )
                          : Center(
                              child: Transform.translate(
                                offset: Offset(
                                  widget.lookTarget.dx * 16,
                                  widget.lookTarget.dy * 16,
                                ),
                                child: Container(
                                  width: 42,
                                  height: 42,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: RadialGradient(
                                      colors: [
                                        Color(0xFF3B82F6),
                                        Color(0xFF1D4ED8),
                                        Color(0xFF0B1220),
                                      ],
                                      stops: [0.2, 0.55, 1.0],
                                    ),
                                  ),
                                  child: Align(
                                    alignment: const Alignment(-0.4, -0.4),
                                    child: Container(
                                      width: 11,
                                      height: 11,
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
    );
  }
}

/// Elliptical orbiting stars above the eyes when dizzy
class _RevolvingStars extends StatelessWidget {
  final double progress;

  const _RevolvingStars({required this.progress});

  @override
  Widget build(BuildContext context) {
    const int starCount = 4;
    const double radiusX = 86;
    const double radiusY = 12;

    final List<({double depth, Widget widget})> stars = [];

    for (int i = 0; i < starCount; i++) {
      final double angle =
          (progress * 2 * math.pi) + (i * (2 * math.pi / starCount));
      final double dx = math.cos(angle) * radiusX;
      final double dy = math.sin(angle) * radiusY;
      final double depth = (math.sin(angle) + 1) / 2; // 0 (back) -> 1 (front)
      final double size = 18 + (depth * 10);

      stars.add((
        depth: depth,
        widget: Align(
          alignment: Alignment.center,
          child: Transform.translate(
            offset: Offset(dx, dy),
            child: Transform.rotate(
              angle: angle * 1.5,
              child: Icon(
                Icons.star_rounded,
                size: size,
                color: i.isEven
                    ? const Color(0xFFF59E0B)
                    : const Color(0xFFFBBF24),
                shadows: [
                  Shadow(
                    color: const Color(0xFFF59E0B).withOpacity(0.45),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
          ),
        ),
      ));
    }

    // Sort so back stars render behind front stars
    stars.sort((a, b) => a.depth.compareTo(b.depth));

    return Stack(
      clipBehavior: Clip.none,
      children: stars.map((e) => e.widget).toList(),
    );
  }
}

/// Smooth 4-layer blue waves background
class _WaveBackground extends StatelessWidget {
  const _WaveBackground();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _WavePainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    void drawWave({
      required Path curve,
      required Color fillColor,
      required Color edgeColor,
    }) {
      final fillPath = Path.from(curve)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();

      canvas.drawPath(fillPath, Paint()..color = fillColor);
      canvas.drawPath(
        curve,
        Paint()
          ..color = edgeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }

    drawWave(
      curve: Path()
        ..moveTo(0, h * 0.24)
        ..cubicTo(w * 0.22, h * 0.14, w * 0.52, h * 0.34, w, h * 0.20),
      fillColor: const Color(0xFFE3F2FD).withOpacity(0.9),
      edgeColor: const Color(0xFFBBDEFB).withOpacity(0.7),
    );

    drawWave(
      curve: Path()
        ..moveTo(0, h * 0.44)
        ..cubicTo(w * 0.30, h * 0.32, w * 0.65, h * 0.56, w, h * 0.38),
      fillColor: const Color(0xFFCCE6FA).withOpacity(0.88),
      edgeColor: const Color(0xFF90CAF9).withOpacity(0.65),
    );

    drawWave(
      curve: Path()
        ..moveTo(0, h * 0.66)
        ..cubicTo(w * 0.28, h * 0.52, w * 0.62, h * 0.78, w, h * 0.60),
      fillColor: const Color(0xFFB3D9F7).withOpacity(0.85),
      edgeColor: const Color(0xFF64B5F6).withOpacity(0.55),
    );

    drawWave(
      curve: Path()
        ..moveTo(0, h * 0.84)
        ..quadraticBezierTo(w * 0.48, h * 0.72, w, h * 0.86),
      fillColor: const Color(0xFF9BCBF2).withOpacity(0.82),
      edgeColor: const Color(0xFF42A5F5).withOpacity(0.45),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}