import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/app_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  bool register = false;
  bool obscure = true;
  bool loading = false;
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();

  late final AnimationController _animController;
  late final AnimationController _ambientController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
    _slideAnim = Tween<Offset>(begin: const Offset(0, .045), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
        );
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _ambientController.dispose();
    name.dispose();
    email.dispose();
    phone.dispose();
    password.dispose();
    super.dispose();
  }

  void _toggleMode() {
    _animController.reverse().then((_) {
      setState(() => register = !register);
      _animController.forward();
    });
  }

  Future<void> _login() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => loading = true);
    final state = context.read<AppState>();
    try {
      if (register) {
        await state.register(
          fullName: name.text,
          email: email.text,
          phone: phone.text,
          password: password.text,
        );
      } else {
        await state.signIn(email: email.text, password: password.text);
      }
      if (!mounted) return;
      context.go(state.isAdmin ? '/admin' : '/home');
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(state.error ?? 'Unable to sign in. Please try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _forgotPassword() async {
    final requestedEmail = await showDialog<String>(
      context: context,
      builder: (_) => _ResetPasswordDialog(initialEmail: email.text.trim()),
    );
    if (requestedEmail == null || !mounted) return;

    setState(() => loading = true);
    final state = context.read<AppState>();
    try {
      await state.sendPasswordResetEmail(requestedEmail);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            'If an account exists for this email, a reset link has been sent.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(state.error ?? 'Unable to send the reset email.'),
        ),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF120A08),
      body: Stack(
        children: [
          Positioned.fill(
            child: _AnimatedBackdrop(animation: _ambientController),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth >= 900;
              final outerPadding = isDesktop ? 34.0 : 0.0;

              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: SafeArea(
                    top: !isDesktop,
                    bottom: !isDesktop,
                    child: TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 800),
                      curve: Curves.easeOutCubic,
                      tween: Tween(begin: 0, end: 1),
                      builder: (context, entrance, child) => Opacity(
                        opacity: entrance,
                        child: Transform.translate(
                          offset: Offset(0, 22 * (1 - entrance)),
                          child: child,
                        ),
                      ),
                      child: Center(
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 1200),
                          margin: EdgeInsets.all(outerPadding),
                          decoration: BoxDecoration(
                            color: const Color(0xE61B100D),
                            borderRadius: BorderRadius.circular(
                              isDesktop ? 30 : 0,
                            ),
                            border: isDesktop
                                ? Border.all(color: const Color(0x26FFFFFF))
                                : null,
                            boxShadow: isDesktop
                                ? const [
                                    BoxShadow(
                                      color: Color(0x99000000),
                                      blurRadius: 70,
                                      offset: Offset(0, 30),
                                    ),
                                    BoxShadow(
                                      color: Color(0x243E9E77),
                                      blurRadius: 90,
                                      spreadRadius: -28,
                                      offset: Offset(-30, -10),
                                    ),
                                  ]
                                : null,
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: isDesktop
                              ? SizedBox(
                                  height: (constraints.maxHeight - 68).clamp(
                                    680.0,
                                    820.0,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Expanded(
                                        flex: 11,
                                        child: _LoginHero(
                                          animation: _ambientController,
                                        ),
                                      ),
                                      Expanded(
                                        flex: 9,
                                        child: _buildFormPanel(),
                                      ),
                                    ],
                                  ),
                                )
                              : Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      height: 270,
                                      width: double.infinity,
                                      child: _LoginHero(
                                        compact: true,
                                        animation: _ambientController,
                                      ),
                                    ),
                                    _buildFormPanel(),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFormPanel() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xF2271814), Color(0xFA160D0B)],
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: FadeTransition(
            opacity: _fadeAnim,
            child: SlideTransition(
              position: _slideAnim,
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      register ? 'Create Account' : 'Sign In',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: const Color(0xFFFFF8F1),
                            fontSize: 36,
                            height: 1.1,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      register
                          ? 'Reserve your table and enjoy a more personal dining experience.'
                          : 'Sign in to manage reservations, orders, and your dining preferences.',
                      style: const TextStyle(
                        color: Color(0xBFF8E8DD),
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: 30),
                    if (register) ...[
                      _authField(
                        controller: name,
                        label: 'Full name',
                        icon: Icons.person_outline_rounded,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        validator: (value) =>
                            (value == null || value.trim().isEmpty)
                            ? 'Please enter your full name'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      _authField(
                        controller: phone,
                        label: 'Phone number',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.telephoneNumber],
                        validator: (value) =>
                            (value == null || value.trim().length < 8)
                            ? 'Please enter a valid phone number'
                            : null,
                      ),
                      const SizedBox(height: 16),
                    ],
                    _authField(
                      controller: email,
                      label: 'Email address',
                      icon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      validator: (value) {
                        final normalized = value?.trim() ?? '';
                        if (normalized.isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!normalized.contains('@') ||
                            !normalized.contains('.')) {
                          return 'Please enter a valid email address';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _authField(
                      controller: password,
                      label: 'Password',
                      icon: Icons.lock_outline_rounded,
                      obscureText: obscure,
                      textInputAction: TextInputAction.done,
                      autofillHints: [
                        register
                            ? AutofillHints.newPassword
                            : AutofillHints.password,
                      ],
                      onFieldSubmitted: (_) => loading ? null : _login(),
                      suffixIcon: IconButton(
                        tooltip: obscure ? 'Show password' : 'Hide password',
                        onPressed: () => setState(() => obscure = !obscure),
                        icon: Icon(
                          obscure
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                      validator: (value) => (value == null || value.length < 6)
                          ? 'Password must be at least 6 characters'
                          : null,
                    ),
                    if (!register)
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFFFFA77D),
                            ),
                            onPressed: loading ? null : _forgotPassword,
                            child: const Text('Forgot password?'),
                          ),
                        ),
                      )
                    else
                      const SizedBox(height: 20),
                    if (!register) const SizedBox(height: 14),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFE4572E),
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(56),
                        elevation: 10,
                        shadowColor: const Color(0x99E4572E),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: loading ? null : _login,
                      child: loading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : Text(register ? 'Register' : 'Sign In'),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFFFA77D),
                      ),
                      onPressed: loading ? null : _toggleMode,
                      child: Text(
                        register
                            ? 'Already have an account? Sign in'
                            : "Don't have an account? Register",
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _authField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    Iterable<String>? autofillHints,
    bool obscureText = false,
    Widget? suffixIcon,
    ValueChanged<String>? onFieldSubmitted,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0x24FFFFFF)),
    );
    return TextFormField(
      style: const TextStyle(color: Color(0xFFFFF8F1)),
      cursorColor: const Color(0xFFFFA77D),
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      onFieldSubmitted: onFieldSubmitted,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xA6F8E8DD)),
        floatingLabelStyle: const TextStyle(color: Color(0xFFFFA77D)),
        prefixIcon: Icon(icon, color: const Color(0xCCF8E8DD)),
        suffixIconColor: const Color(0xCCF8E8DD),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: const Color(0x0FFFFFFF),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: Color(0xFFFF8A5C), width: 1.6),
        ),
        errorStyle: const TextStyle(color: Color(0xFFFFA59A)),
      ),
      validator: validator,
    );
  }
}

class _ResetPasswordDialog extends StatefulWidget {
  const _ResetPasswordDialog({required this.initialEmail});

  final String initialEmail;

  @override
  State<_ResetPasswordDialog> createState() => _ResetPasswordDialogState();
}

class _ResetPasswordDialogState extends State<_ResetPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(context, _emailController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF241511),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0x24FFFFFF)),
      ),
      title: const Text(
        'Reset Password',
        style: TextStyle(color: Color(0xFFFFF8F1)),
      ),
      content: SizedBox(
        width: 380,
        child: Form(
          key: _formKey,
          child: TextFormField(
            controller: _emailController,
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
            style: const TextStyle(color: Color(0xFFFFF8F1)),
            cursorColor: const Color(0xFFFFA77D),
            decoration: InputDecoration(
              labelText: 'Email address',
              labelStyle: const TextStyle(color: Color(0xA6F8E8DD)),
              floatingLabelStyle: const TextStyle(color: Color(0xFFFFA77D)),
              prefixIcon: const Icon(
                Icons.mail_outline_rounded,
                color: Color(0xCCF8E8DD),
              ),
              filled: true,
              fillColor: const Color(0x0FFFFFFF),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0x24FFFFFF)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0x24FFFFFF)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: Color(0xFFFF8A5C),
                  width: 1.6,
                ),
              ),
              errorStyle: const TextStyle(color: Color(0xFFFFA59A)),
            ),
            validator: (value) {
              final normalized = value?.trim() ?? '';
              if (normalized.isEmpty ||
                  !normalized.contains('@') ||
                  !normalized.contains('.')) {
                return 'Please enter a valid email address';
              }
              return null;
            },
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
      actions: [
        TextButton(
          style: TextButton.styleFrom(foregroundColor: const Color(0xFFDBC2B5)),
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFE4572E),
          ),
          onPressed: _submit,
          child: const Text('Send Reset Email'),
        ),
      ],
    );
  }
}

class _AnimatedBackdrop extends StatelessWidget {
  const _AnimatedBackdrop({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final phase = reduceMotion ? 0.0 : animation.value * math.pi * 2;
        return Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0D1512),
                    Color(0xFF1A0E0B),
                    Color(0xFF090706),
                  ],
                  stops: [0, .52, 1],
                ),
              ),
            ),
            Positioned(
              left: -110 + math.sin(phase) * 42,
              top: -90 + math.cos(phase) * 30,
              child: const _GlowOrb(size: 360, color: Color(0x553E9E77)),
            ),
            Positioned(
              right: -100 + math.cos(phase) * 55,
              bottom: -130 + math.sin(phase) * 38,
              child: const _GlowOrb(size: 420, color: Color(0x66E4572E)),
            ),
            Positioned(
              right: 25 + math.sin(phase + 1.7) * 28,
              top: 40 + math.cos(phase + 1.7) * 24,
              child: const _GlowOrb(size: 180, color: Color(0x3348A985)),
            ),
          ],
        );
      },
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: .22),
        boxShadow: [BoxShadow(color: color, blurRadius: 130, spreadRadius: 28)],
      ),
    );
  }
}

class _LoginHero extends StatelessWidget {
  const _LoginHero({required this.animation, this.compact = false});

  final Animation<double> animation;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            final wave = math.sin(animation.value * math.pi * 2);
            return Transform.scale(scale: 1.035 + (wave * .008), child: child);
          },
          child: Image.network(
            'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?auto=format&fit=crop&w=1600&q=85',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(color: AppColors.textBrown),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0x14000000), Color(0xE6150907)],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.all(compact ? 24 : 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0x66FFFFFF), Color(0x1AFFFFFF)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: .22),
                      ),
                    ),
                    child: const Icon(
                      Icons.restaurant_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Rustic\nKitchen',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      height: 1.05,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              if (!compact)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .18),
                    ),
                  ),
                  child: const Text(
                    'FINE DINING · WARM MOMENTS',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              if (!compact) const SizedBox(height: 20),
              Text(
                compact
                    ? 'Good food.\nBeautiful moments.'
                    : 'Where every table\nhas a story.',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  color: Colors.white,
                  fontSize: compact ? 34 : 52,
                  height: 1.05,
                ),
              ),
              if (!compact) ...[
                const SizedBox(height: 20),
                Text(
                  'Thoughtful dishes, warm service, and a place that always feels like yours.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .82),
                    fontSize: 16,
                    height: 1.6,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
