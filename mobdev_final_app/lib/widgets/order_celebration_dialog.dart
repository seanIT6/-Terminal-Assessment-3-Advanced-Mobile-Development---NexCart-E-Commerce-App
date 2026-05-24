import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../constants/celebration_assets.dart';
import '../theme/app_theme.dart';

/// 3D pop-up success card with falling Chibi Dante “confetti” after order finalize.
class OrderCelebrationDialog extends StatefulWidget {
  const OrderCelebrationDialog({
    super.key,
    required this.statusHint,
  });

  final String statusHint;

  static Future<void> show(BuildContext context, {required String statusHint}) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Order placed',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (ctx, animation, secondaryAnimation) {
        return OrderCelebrationDialog(statusHint: statusHint);
      },
      transitionBuilder: (ctx, animation, secondaryAnimation, child) {
        final curve = CurvedAnimation(parent: animation, curve: Curves.elasticOut);
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: curve, child: child),
        );
      },
    );
  }

  @override
  State<OrderCelebrationDialog> createState() => _OrderCelebrationDialogState();
}

class _OrderCelebrationDialogState extends State<OrderCelebrationDialog>
    with TickerProviderStateMixin {
  static const _particleCount = 14;

  late final AnimationController _pop;
  late final AnimationController _rain;
  late final Animation<double> _scale;
  late final Animation<double> _tilt;

  @override
  void initState() {
    super.initState();
    _pop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _rain = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _scale = Tween<double>(begin: 0.3, end: 1).animate(
      CurvedAnimation(parent: _pop, curve: Curves.elasticOut),
    );
    _tilt = Tween<double>(begin: 0.25, end: 0).animate(
      CurvedAnimation(parent: _pop, curve: Curves.easeOutCubic),
    );
    _pop.forward();
  }

  @override
  void dispose() {
    _rain.dispose();
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;

          return Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _rain,
                builder: (context, _) {
                  return Stack(
                    clipBehavior: Clip.none,
                    children: List.generate(_particleCount, (i) {
                      final seed = (i + 1) * 47.0;
                      final t = (_rain.value + seed * 0.013) % 1.0;
                      final x = (seed * 0.17) % 1.0 * (w - 56);
                      final y = t * (h + 80) - 40;
                      final spin = t * math.pi * 4 + seed;
                      final size = 36.0 + (seed % 20);

                      return Positioned(
                        left: x,
                        top: y,
                        child: Transform.rotate(
                          angle: spin,
                          child: Opacity(
                            opacity: 0.85,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.asset(
                                CelebrationAssets.chibiDante,
                                width: size,
                                height: size,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
              AnimatedBuilder(
                animation: _pop,
                builder: (context, child) {
                  final matrix = Matrix4.identity()
                    ..setEntry(3, 2, 0.0012)
                    ..rotateX(_tilt.value)
                    ..rotateY(_tilt.value * 0.6);
                  return Transform(
                    alignment: Alignment.center,
                    transform: matrix,
                    child: Transform.scale(scale: _scale.value, child: child),
                  );
                },
                child: _SuccessCard(
                  statusHint: widget.statusHint,
                  onDone: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SuccessCard extends StatelessWidget {
  const _SuccessCard({
    required this.statusHint,
    required this.onDone,
  });

  final String statusHint;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 28),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.brandRed.withValues(alpha: 0.35),
            blurRadius: 32,
            offset: const Offset(0, 16),
            spreadRadius: 2,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.brandRed.withValues(alpha: 0.35),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                CelebrationAssets.chibiDante,
                width: 120,
                height: 120,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Order placed!',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.brandRed,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            statusHint,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onDone,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Awesome!'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
