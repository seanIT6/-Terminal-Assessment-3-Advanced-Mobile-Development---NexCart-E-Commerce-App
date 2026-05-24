import 'package:flutter/material.dart';

enum VoucherType { shop, shipping, cashback, discount }

class VoucherTile extends StatelessWidget {
  const VoucherTile({
    super.key,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.code,
    required this.selected,
    required this.onTap,
  });

  final VoucherType type;
  final String title;
  final String subtitle;
  final String code;
  final bool selected;
  final VoidCallback onTap;

  static String assetFor(VoucherType type) {
    switch (type) {
      case VoucherType.shop:
        return 'assets/vouchers/shop_voucher.png';
      case VoucherType.shipping:
        return 'assets/vouchers/shipping_voucher.png';
      case VoucherType.cashback:
        return 'assets/vouchers/cashback_voucher.png';
      case VoucherType.discount:
        return 'assets/vouchers/discount_voucher.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(type);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? style.accent : Colors.white.withValues(alpha: 0.35),
                width: selected ? 2.5 : 1,
              ),
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: style.gradient,
              ),
              boxShadow: [
                BoxShadow(
                  color: style.accent.withValues(alpha: selected ? 0.35 : 0.15),
                  blurRadius: selected ? 12 : 6,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                _VoucherIllustration(type: type, style: style),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            code,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: Icon(
                    selected ? Icons.check_circle : Icons.circle_outlined,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static _VoucherStyle _styleFor(VoucherType type) {
    switch (type) {
      case VoucherType.shop:
        return const _VoucherStyle(
          gradient: [Color(0xFF8B0000), Color(0xFFD32F2F)],
          accent: Color(0xFFFF8A80),
          icon: Icons.storefront_rounded,
          badge: 'SHOP',
        );
      case VoucherType.shipping:
        return const _VoucherStyle(
          gradient: [Color(0xFF0D47A1), Color(0xFF1565C0)],
          accent: Color(0xFF90CAF9),
          icon: Icons.local_shipping_rounded,
          badge: 'SHIP',
        );
      case VoucherType.cashback:
        return const _VoucherStyle(
          gradient: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
          accent: Color(0xFFA5D6A7),
          icon: Icons.savings_rounded,
          badge: 'CASH',
        );
      case VoucherType.discount:
        return const _VoucherStyle(
          gradient: [Color(0xFF4A148C), Color(0xFF7B1FA2)],
          accent: Color(0xFFCE93D8),
          icon: Icons.discount_rounded,
          badge: 'OFF',
        );
    }
  }
}

class _VoucherStyle {
  const _VoucherStyle({
    required this.gradient,
    required this.accent,
    required this.icon,
    required this.badge,
  });

  final List<Color> gradient;
  final Color accent;
  final IconData icon;
  final String badge;
}

class _VoucherIllustration extends StatelessWidget {
  const _VoucherIllustration({required this.type, required this.style});

  final VoucherType type;
  final _VoucherStyle style;

  @override
  Widget build(BuildContext context) {
    final assetPath = VoucherTile.assetFor(type);

    return SizedBox(
      width: 92,
      height: 92,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
              ),
              child: Image.asset(
                assetPath,
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Icon(
                  style.icon,
                  size: 38,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          Positioned(
            top: 8,
            right: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                style.badge,
                style: TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w900,
                  color: style.gradient.first,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
