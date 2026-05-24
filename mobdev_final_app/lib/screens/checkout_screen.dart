import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/product_detail_data.dart';
import '../models/pending_checkout.dart';
import '../providers/cart_provider.dart';
import '../providers/chat_provider.dart';
import '../providers/wallet_provider.dart';
import '../services/location_service.dart';
import '../services/preferences_service.dart';
import '../utils/checkout_math.dart';
import '../utils/currency_format.dart';
import '../utils/responsive.dart';
import '../constants/wallet_assets.dart';
import '../widgets/brand_logo.dart';
import '../widgets/payment_summary.dart';
import '../widgets/section_card.dart';
import '../widgets/voucher_tile.dart';
import 'store_chat_detail_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key, this.cartVoucher});

  final String? cartVoucher;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _addressCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  final _paymentDetailsCtrl = TextEditingController();

  bool _productProtection = false;
  bool _eReceipt = true;
  String _shipping = 'Door-to-Door Delivery';
  bool _shopVoucher = false;
  bool _voucherShipping = false;
  bool _voucherCashback = false;
  bool _voucherDiscount = false;
  bool _useCoins = false;

  String _selectedPayment = 'wallet';
  int? _payLaterMonths = 1;
  bool _addressLoaded = false;
  bool _locating = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_addressLoaded) {
      _addressCtrl.text = context.read<PreferencesService>().deliveryAddress;
      _addressLoaded = true;
    }
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    _messageCtrl.dispose();
    _paymentDetailsCtrl.dispose();
    super.dispose();
  }

  double _cartVoucherDiscount(double merchandiseBase) {
    if (widget.cartVoucher == 'SAVE10') return merchandiseBase * 0.1;
    return 0;
  }

  CheckoutBreakdown _breakdown(CartProvider cart, WalletProvider wallet) {
    final base = cart.selectedTotal;
    final preTax = CheckoutMath.calculate(
      merchandiseBase: base,
      productProtection: _productProtection,
      shippingMethod: _shipping,
      shopVoucherApplied: _shopVoucher,
      cartVoucherDiscount: _cartVoucherDiscount(base),
      shippingVoucher: _voucherShipping,
      cashbackVoucher: _voucherCashback,
      discountVoucher: _voucherDiscount,
      payLater: _selectedPayment == 'paylater',
      payLaterMonths: _payLaterMonths,
    );
    final coins = _useCoins ? wallet.maxCoinsForTotal(preTax.totalPayment) : 0.0;
    return CheckoutMath.calculate(
      merchandiseBase: base,
      productProtection: _productProtection,
      shippingMethod: _shipping,
      shopVoucherApplied: _shopVoucher,
      cartVoucherDiscount: _cartVoucherDiscount(base),
      shippingVoucher: _voucherShipping,
      cashbackVoucher: _voucherCashback,
      discountVoucher: _voucherDiscount,
      payLater: _selectedPayment == 'paylater',
      payLaterMonths: _payLaterMonths,
      coinsDiscount: coins,
    );
  }

  String _paymentLabel() {
    switch (_selectedPayment) {
      case 'wallet':
        return 'NexCart Wallet';
      case 'paylater':
        return 'NexCart PayLater (${_payLaterMonths ?? 1} months)';
      case 'cod':
        return 'Cash on Delivery';
      case 'ewallet':
        return 'E-Wallet';
      case 'banking':
        return 'Online Banking';
      case 'card':
        return 'Credit Card';
      default:
        return 'NexCart Wallet';
    }
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _locating = true);
    try {
      final address = await LocationService.instance.getCurrentAddress();
      if (!mounted) return;
      if (address != null && address.isNotEmpty) {
        _addressCtrl.text = address;
        await context.read<PreferencesService>().setDeliveryAddress(address);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _placeOrder() async {
    final cart = context.read<CartProvider>();
    final wallet = context.read<WalletProvider>();
    final chat = context.read<ChatProvider>();
    final prefs = context.read<PreferencesService>();

    final lines = cart.selectedLines;
    if (lines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select items in cart first.')),
      );
      return;
    }

    if (_addressCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Delivery address is required.')),
      );
      return;
    }

    if (_selectedPayment == 'paylater' && _payLaterMonths == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose a NexCart PayLater installment period.')),
      );
      return;
    }

    await prefs.setDeliveryAddress(_addressCtrl.text);

    final summary = _breakdown(cart, wallet);
    final storeName = ProductDetailData.shopFor(lines.first.product).name;

    final pending = PendingCheckout(
      lines: lines,
      breakdown: summary,
      paymentMethodLabel: _paymentLabel(),
      address: _addressCtrl.text.trim(),
      shippingMethod: _shipping,
      productProtection: _productProtection,
      messageSeller: _messageCtrl.text,
      eReceipt: _eReceipt,
      installmentMonths:
          _selectedPayment == 'paylater' ? _payLaterMonths?.toString() : null,
      coinsUsed: summary.coinsDiscount,
      storeName: storeName,
      cartVoucher: widget.cartVoucher,
    );

    final result = await chat.sendOrderConfirmation(pending);

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => StoreChatDetailScreen(
          threadId: result.threadId,
          pendingMessageId: result.messageId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final currency = AppCurrency.formatter;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        elevation: 0,
      ),
      body: Consumer2<CartProvider, WalletProvider>(
        builder: (context, cart, wallet, _) {
          final lines = cart.selectedLines;
          if (lines.isEmpty) {
            return const Center(child: Text('No selected items to checkout.'));
          }

          final summary = _breakdown(cart, wallet);
          final maxCoins = wallet.maxCoinsForTotal(
            CheckoutMath.calculate(
              merchandiseBase: cart.selectedTotal,
              productProtection: _productProtection,
              shippingMethod: _shipping,
              shopVoucherApplied: _shopVoucher,
              cartVoucherDiscount: _cartVoucherDiscount(cart.selectedTotal),
              shippingVoucher: _voucherShipping,
              cashbackVoucher: _voucherCashback,
              discountVoucher: _voucherDiscount,
              payLater: _selectedPayment == 'paylater',
              payLaterMonths: _payLaterMonths,
            ).totalPayment,
          );

          final content = ListView(
            padding: Responsive.pagePadding(width),
            children: [
              SectionCard(
                title: 'Delivery address',
                icon: Icons.location_on_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _addressCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Street, city, postal code, phone',
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _locating ? null : _useCurrentLocation,
                      icon: _locating
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.my_location),
                      label: Text(
                        _locating
                            ? 'Getting your location...'
                            : 'Use current location (GPS)',
                      ),
                    ),
                  ],
                ),
              ),
              SectionCard(
                title: 'Products',
                icon: Icons.shopping_bag_outlined,
                child: Column(
                  children: lines.map((line) {
                    final p = line.product;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest,
                              width: 52,
                              height: 52,
                              padding: const EdgeInsets.all(4),
                              child: Image.network(p.image, fit: BoxFit.contain),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  'Qty: ${line.quantity}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            currency.format(line.lineTotal),
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              SectionCard(
                title: 'Order options',
                icon: Icons.tune,
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Product Protection'),
                      subtitle: const Text('Extra care and protection (+5%)'),
                      value: _productProtection,
                      onChanged: (v) => setState(() => _productProtection = v),
                    ),
                    TextField(
                      controller: _messageCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Message for Seller',
                      ),
                      maxLines: 2,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('E-receipt'),
                      value: _eReceipt,
                      onChanged: (v) => setState(() => _eReceipt = v),
                    ),
                  ],
                ),
              ),
              SectionCard(
                title: 'Shipping option',
                icon: Icons.local_shipping_outlined,
                child: Column(
                  children: [
                    _selectTile(
                      selected: _shipping == 'Door-to-Door Delivery',
                      title: 'Door-to-Door Delivery',
                      subtitle: currency.format(CheckoutMath.shippingDoorToDoor),
                      onTap: () => setState(() => _shipping = 'Door-to-Door Delivery'),
                    ),
                    _selectTile(
                      selected: _shipping == 'Self Pick-Up',
                      title: 'Self Pick-Up',
                      subtitle: 'Free',
                      onTap: () => setState(() => _shipping = 'Self Pick-Up'),
                    ),
                  ],
                ),
              ),
              SectionCard(
                title: 'Vouchers',
                icon: Icons.local_offer_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Shop Voucher',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    VoucherTile(
                      type: VoucherType.shop,
                      title: 'Shop Voucher',
                      subtitle: '5% off merchandise',
                      code: CheckoutMath.shopVoucherCode,
                      selected: _shopVoucher,
                      onTap: () => setState(() => _shopVoucher = !_shopVoucher),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Platform Vouchers',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    VoucherTile(
                      type: VoucherType.shipping,
                      title: 'Shipping Voucher',
                      subtitle: '₱20 off shipping fee',
                      code: 'SHIP20',
                      selected: _voucherShipping,
                      onTap: () => setState(() => _voucherShipping = !_voucherShipping),
                    ),
                    VoucherTile(
                      type: VoucherType.cashback,
                      title: 'Cashback Voucher',
                      subtitle: '2% cashback on merchandise',
                      code: 'CASH2',
                      selected: _voucherCashback,
                      onTap: () => setState(() => _voucherCashback = !_voucherCashback),
                    ),
                    VoucherTile(
                      type: VoucherType.discount,
                      title: 'Discount Voucher',
                      subtitle: '5% off merchandise',
                      code: 'SAVE5',
                      selected: _voucherDiscount,
                      onTap: () => setState(() => _voucherDiscount = !_voucherDiscount),
                    ),
                    if (widget.cartVoucher != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .primaryContainer
                              .withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle_outline),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Cart voucher ${widget.cartVoucher} applied',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SectionCard(
                title: 'Payment methods',
                icon: Icons.payments_outlined,
                child: Column(
                  children: [
                    _payOption('wallet', 'NexCart Wallet', 'In-app NexCart wallet balance'),
                    _payOption('paylater', 'NexCart PayLater', 'Installment with interest'),
                    if (_selectedPayment == 'paylater') ...[
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 8),
                          child: Text('Choose installment period:'),
                        ),
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [1, 3, 6, 12].map((m) {
                          final rate = CheckoutMath.payLaterInterestRate(m);
                          return ChoiceChip(
                            label: Text(
                              '$m mo (${(rate * 100).toStringAsFixed(0)}% interest)',
                            ),
                            selected: _payLaterMonths == m,
                            onSelected: (_) => setState(() => _payLaterMonths = m),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 8),
                    ],
                    const Divider(),
                    _payOption('cod', 'Cash on Delivery', null),
                    _payOption('ewallet', 'E-Wallet', null),
                    _payOption('banking', 'Online Banking', null),
                    _payOption('card', 'Credit Card', null),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _paymentDetailsCtrl,
                      decoration: InputDecoration(
                        labelText: 'Payment reference',
                        hintText: _selectedPayment == 'paylater'
                            ? 'PayLater account / reference'
                            : 'Account, card last 4 digits, or reference',
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              SectionCard(
                title: 'NexCart Coins',
                icon: Icons.monetization_on_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: BrandLogo(
                        assetPath: WalletAssets.nexcartCoins,
                        size: 48,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Use NexCart Coins'),
                      subtitle: Text(
                        wallet.coinsBalance > 0
                            ? 'You have ${wallet.coinsBalance.toStringAsFixed(0)} coins '
                                '(save up to ${AppCurrency.format(maxCoins)})'
                            : 'No coins available',
                      ),
                      value: _useCoins && wallet.coinsBalance > 0,
                      onChanged: wallet.coinsBalance > 0
                          ? (v) => setState(() => _useCoins = v)
                          : null,
                    ),
                  ],
                ),
              ),
              SectionCard(
                title: 'Payment details',
                icon: Icons.receipt_long_outlined,
                child: PaymentSummary(
                  breakdown: summary,
                  showPayLaterInterest: _selectedPayment == 'paylater',
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _placeOrder,
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      'Continue to Store Chat · ${currency.format(summary.totalPayment)}',
                    ),
                  ),
                ),
              ),
            ],
          );

          return Responsive.constrainContent(context: context, child: content);
        },
      ),
    );
  }

  String? _logoForPayment(String value) {
    switch (value) {
      case 'wallet':
        return WalletAssets.nexcartWallet;
      case 'paylater':
        return WalletAssets.nexcartPaylater;
      default:
        return null;
    }
  }

  Widget _payOption(String value, String title, String? subtitle) {
    return _selectTile(
      selected: _selectedPayment == value,
      title: title,
      subtitle: subtitle,
      logoAsset: _logoForPayment(value),
      onTap: () {
        setState(() {
          _selectedPayment = value;
          if (value == 'paylater') {
            _payLaterMonths ??= 1;
          }
        });
      },
    );
  }

  Widget _selectTile({
    required bool selected,
    required String title,
    String? subtitle,
    String? logoAsset,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            selected ? Icons.radio_button_checked : Icons.radio_button_off,
            color: selected ? Theme.of(context).colorScheme.primary : null,
          ),
          if (logoAsset != null) ...[
            const SizedBox(width: 8),
            BrandLogo(assetPath: logoAsset, size: 36),
          ],
        ],
      ),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      onTap: onTap,
    );
  }
}
