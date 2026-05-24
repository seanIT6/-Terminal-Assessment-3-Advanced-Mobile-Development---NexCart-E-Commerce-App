import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';

/// Demo login — any valid email + password with 6+ characters.
const kDemoLoginEmail = 'student@school.edu';
const kDemoLoginPassword = '123456';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController(text: kDemoLoginEmail);
  final _password = TextEditingController(text: kDemoLoginPassword);
  AutovalidateMode _mode = AutovalidateMode.disabled;
  bool _loading = false;
  bool _obscurePassword = true;

  late final AnimationController _entrance;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<Offset> _cardSlide;
  late final Animation<double> _cardFade;
  late final Animation<Offset> _fieldsSlide;
  late final Animation<double> _fieldsFade;
  late final Animation<Offset> _buttonSlide;
  late final Animation<double> _buttonFade;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _logoScale = Tween<double>(begin: 0.6, end: 1).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0, 0.45, curve: Curves.elasticOut),
      ),
    );
    _logoFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0, 0.35, curve: Curves.easeOut),
      ),
    );

    _cardSlide = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.15, 0.55, curve: Curves.easeOutCubic),
      ),
    );
    _cardFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.15, 0.5, curve: Curves.easeOut),
      ),
    );

    _fieldsSlide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.35, 0.75, curve: Curves.easeOutCubic),
      ),
    );
    _fieldsFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.35, 0.7, curve: Curves.easeOut),
      ),
    );

    _buttonSlide = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.55, 0.95, curve: Curves.easeOutCubic),
      ),
    );
    _buttonFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.55, 0.9, curve: Curves.easeOut),
      ),
    );

    _entrance.forward();
  }

  @override
  void dispose() {
    _entrance.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _mode = AutovalidateMode.onUserInteraction);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);
    final err = await context.read<AuthProvider>().login(
          email: _email.text,
          password: _password.text,
        );
    if (!mounted) return;
    setState(() => _loading = false);

    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    }
  }

  void _fillDemoCredentials() {
    _email.text = kDemoLoginEmail;
    _password.text = kDemoLoginPassword;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final maxW = size.width.clamp(0.0, 440.0);

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.14),
                  Theme.of(context).scaffoldBackgroundColor,
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.06),
                ],
              ),
            ),
          ),
          Positioned(
            top: -40,
            right: -30,
            child: _DecorCircle(
              size: 160,
              color: AppTheme.brandRed.withValues(alpha: 0.12),
              anim: _entrance,
              interval: const Interval(0, 0.6, curve: Curves.easeOut),
            ),
          ),
          Positioned(
            bottom: 80,
            left: -50,
            child: _DecorCircle(
              size: 120,
              color: AppTheme.brandRed.withValues(alpha: 0.08),
              anim: _entrance,
              interval: const Interval(0.1, 0.7, curve: Curves.easeOut),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: (size.width * 0.06).clamp(16.0, 32.0),
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxW),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: _mode,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FadeTransition(
                          opacity: _logoFade,
                          child: ScaleTransition(
                            scale: _logoScale,
                            child: Container(
                              padding: const EdgeInsets.all(22),
                              decoration: BoxDecoration(
                                gradient: AppTheme.brandGradient(context),
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.brandRed.withValues(alpha: 0.35),
                                    blurRadius: 24,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  const Icon(
                                    Icons.storefront_rounded,
                                    color: Colors.white,
                                    size: 52,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'NexCart',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Sign in to continue shopping',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: Colors.white.withValues(alpha: 0.92),
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        FadeTransition(
                          opacity: _cardFade,
                          child: SlideTransition(
                            position: _cardSlide,
                            child: Card(
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide(
                                  color: AppTheme.brandRed.withValues(alpha: 0.15),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    FadeTransition(
                                      opacity: _fieldsFade,
                                      child: SlideTransition(
                                        position: _fieldsSlide,
                                        child: Column(
                                          children: [
                                            TextFormField(
                                              controller: _email,
                                              keyboardType: TextInputType.emailAddress,
                                              textInputAction: TextInputAction.next,
                                              decoration: const InputDecoration(
                                                labelText: 'Email',
                                                prefixIcon: Icon(Icons.mail_outline),
                                              ),
                                              validator: Validators.email,
                                            ),
                                            const SizedBox(height: 16),
                                            TextFormField(
                                              controller: _password,
                                              obscureText: _obscurePassword,
                                              textInputAction: TextInputAction.done,
                                              onFieldSubmitted: (_) => _submit(),
                                              decoration: InputDecoration(
                                                labelText: 'Password',
                                                prefixIcon: const Icon(Icons.lock_outline),
                                                suffixIcon: IconButton(
                                                  icon: Icon(
                                                    _obscurePassword
                                                        ? Icons.visibility_outlined
                                                        : Icons.visibility_off_outlined,
                                                  ),
                                                  onPressed: () => setState(
                                                    () => _obscurePassword = !_obscurePassword,
                                                  ),
                                                ),
                                              ),
                                              validator: Validators.password,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    FadeTransition(
                                      opacity: _buttonFade,
                                      child: SlideTransition(
                                        position: _buttonSlide,
                                        child: FilledButton(
                                          onPressed: _loading ? null : _submit,
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 14),
                                            child: _loading
                                                ? const SizedBox(
                                                    height: 22,
                                                    width: 22,
                                                    child: CircularProgressIndicator(
                                                      strokeWidth: 2.5,
                                                      color: Colors.white,
                                                    ),
                                                  )
                                                : const Text(
                                                    'Sign in',
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.w700,
                                                    ),
                                                  ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        FadeTransition(
                          opacity: _buttonFade,
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppTheme.brandRed.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppTheme.brandRed.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  'Demo credentials',
                                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.brandRed,
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Email: $kDemoLoginEmail\nPassword: $kDemoLoginPassword',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Or use any valid email and any password with 6+ characters.',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Theme.of(context).colorScheme.outline,
                                      ),
                                ),
                                const SizedBox(height: 10),
                                TextButton.icon(
                                  onPressed: _fillDemoCredentials,
                                  icon: const Icon(Icons.content_paste_go),
                                  label: const Text('Fill demo credentials'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DecorCircle extends StatelessWidget {
  const _DecorCircle({
    required this.size,
    required this.color,
    required this.anim,
    required this.interval,
  });

  final double size;
  final Color color;
  final Animation<double> anim;
  final Interval interval;

  @override
  Widget build(BuildContext context) {
    final scale = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: anim, curve: interval),
    );
    final fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: anim, curve: interval),
    );

    return FadeTransition(
      opacity: fade,
      child: ScaleTransition(
        scale: scale,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
      ),
    );
  }
}
