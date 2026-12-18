import 'package:material_ui/material_ui.dart';
import '../models/veyra_models.dart';
import '../services/web_auth_bridge.dart';
import '../state/veyra_state.dart';
import '../theme/veyra_theme.dart';
import '../widgets/shopping_bag_sheet.dart';
import 'creator_storefront_screen.dart';
import 'order_detail_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  InputDecoration _sheetFieldDecoration(
    BuildContext context, {
    required String label,
    String? hint,
    IconData? icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon != null ? Icon(icon, size: 18) : null,
      filled: true,
      fillColor: VeyraColors.softSurfaceOf(context),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: VeyraColors.borderOf(context)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: VeyraColors.borderOf(context)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: VeyraColors.accentOf(context), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: VeyraColors.rainbowRed),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: VeyraColors.rainbowRed, width: 1.5),
      ),
    );
  }

  void _openEditAndGmailDialog(BuildContext context, VeyraAppState state) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: state.userName);
    final emailCtrl = TextEditingController(text: state.userEmail);
    final phoneCtrl = TextEditingController(text: state.userPhone);
    final upiCtrl = TextEditingController(text: state.defaultUpi);
    final otpCtrl = TextEditingController();
    bool otpSent = false;
    bool busy = false;
    String? infoMsg;
    String? errMsg;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) => Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
              decoration: BoxDecoration(
                color: VeyraColors.surfaceOf(context),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Account & Verified Gmail',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: nameCtrl,
                        textCapitalization: TextCapitalization.words,
                        validator: (v) => (v == null || v.trim().length < 2)
                            ? 'Enter your full name (min 2 chars).'
                            : null,
                        decoration: _sheetFieldDecoration(
                          context,
                          label: 'Full Name *',
                          icon: Icons.person_outline_rounded,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) {
                          final val = (v ?? '').trim();
                          if (!RegExp(r'^[^@\s]+@gmail\.com$',
                                  caseSensitive: false)
                              .hasMatch(val)) {
                            return 'Enter a valid @gmail.com address.';
                          }
                          return null;
                        },
                        decoration: _sheetFieldDecoration(
                          context,
                          label: 'Gmail Address *',
                          icon: Icons.mail_outline_rounded,
                        ),
                      ),
                      if (otpSent) ...[
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: otpCtrl,
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (!otpSent) return null;
                            if (!RegExp(r'^\d{6}$')
                                .hasMatch((v ?? '').trim())) {
                              return 'Enter 6-digit OTP';
                            }
                            return null;
                          },
                          decoration: _sheetFieldDecoration(
                            context,
                            label: '6-Digit Gmail OTP *',
                            icon: Icons.pin_outlined,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: phoneCtrl,
                        keyboardType: TextInputType.phone,
                        validator: (v) {
                          final digits = (v ?? '')
                              .trim()
                              .replaceFirst(RegExp(r'^\+?91'), '')
                              .replaceAll(RegExp(r'[\s\-]'), '');
                          if (!RegExp(r'^[6-9]\d{9}$').hasMatch(digits)) {
                            return 'Enter a valid 10-digit Indian mobile number.';
                          }
                          return null;
                        },
                        decoration: _sheetFieldDecoration(
                          context,
                          label: 'Mobile Number *',
                          icon: Icons.phone_outlined,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: upiCtrl,
                        validator: (v) {
                          final val = (v ?? '').trim();
                          if (!RegExp(r'^[a-zA-Z0-9._-]+@[a-zA-Z]{2,}$')
                              .hasMatch(val)) {
                            return 'Enter a valid UPI ID (e.g. name@okicici).';
                          }
                          return null;
                        },
                        decoration: _sheetFieldDecoration(
                          context,
                          label: 'Default UPI ID *',
                          icon: Icons.account_balance_outlined,
                        ),
                      ),
                      if (infoMsg != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          infoMsg!,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: VeyraColors.emeraldJade,
                          ),
                        ),
                      ],
                      if (errMsg != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          errMsg!,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: VeyraColors.rainbowRed,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      if (state.isBackendConnected) ...[
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: busy
                                ? null
                                : () async {
                                    if (!formKey.currentState!.validate()) {
                                      return;
                                    }
                                    final clientId =
                                        state.backendHealth?.googleClientId ??
                                            readMetaGoogleClientId();
                                    if (!otpSent &&
                                        clientId != null &&
                                        clientId.endsWith(
                                            '.apps.googleusercontent.com')) {
                                      setModalState(() {
                                        busy = true;
                                        errMsg = null;
                                      });
                                      try {
                                        final token =
                                            await requestGoogleAccessToken(
                                                clientId);
                                        final bundle = await state.api
                                            .signInWithGoogleToken(
                                          accessToken: token,
                                          role: state.role,
                                          phone: phoneCtrl.text.trim(),
                                        );
                                        if (!ctx.mounted) return;
                                        Navigator.of(ctx).pop();
                                        state.applySessionBundle(bundle);
                                        return;
                                      } catch (e) {
                                        setModalState(() {
                                          busy = false;
                                          errMsg = e.toString();
                                        });
                                        return;
                                      }
                                    }

                                    setModalState(() {
                                      busy = true;
                                      errMsg = null;
                                    });
                                    try {
                                      if (!otpSent) {
                                        final res =
                                            await state.api.requestGmailOtp(
                                          email: emailCtrl.text.trim(),
                                          name: nameCtrl.text.trim(),
                                        );
                                        setModalState(() {
                                          otpSent = true;
                                          busy = false;
                                          infoMsg = res.deliveryMode ==
                                                  'gmail_smtp'
                                              ? res.message
                                              : '${res.message} Sandbox OTP: ${res.devOtp}';
                                        });
                                      } else {
                                        final bundle =
                                            await state.api.verifyGmailOtp(
                                          email: emailCtrl.text.trim(),
                                          code: otpCtrl.text.trim(),
                                          role: state.role,
                                          name: nameCtrl.text.trim(),
                                          phone: phoneCtrl.text.trim(),
                                        );
                                        state.applySessionBundle(bundle);
                                        state.updateUserProfile(
                                          name: nameCtrl.text,
                                          phone: phoneCtrl.text,
                                          upi: upiCtrl.text,
                                        );
                                        if (!ctx.mounted) return;
                                        Navigator.of(ctx).pop();
                                      }
                                    } catch (e) {
                                      setModalState(() {
                                        busy = false;
                                        errMsg = e.toString();
                                      });
                                    }
                                  },
                            icon: const Icon(Icons.verified_user_outlined,
                                size: 17),
                            label: Text(
                              otpSent
                                  ? 'Confirm OTP & Verify Gmail'
                                  : 'Verify Gmail via Backend OTP',
                            ),
                            style: OutlinedButton.styleFrom(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: busy
                              ? null
                              : () {
                                  if (!formKey.currentState!.validate()) return;
                                  state.updateUserProfile(
                                    name: nameCtrl.text,
                                    phone: phoneCtrl.text,
                                    upi: upiCtrl.text,
                                  );
                                  if (!state.isBackendConnected) {
                                    state.linkGmail(
                                      emailCtrl.text,
                                      name: nameCtrl.text,
                                    );
                                  }
                                  Navigator.of(ctx).pop();
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: VeyraColors.inkOf(context),
                            foregroundColor: VeyraColors.pageBgOf(context),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                          child: const Text('Save Profile Changes'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _openAddAddressDialog(BuildContext context, VeyraAppState state) {
    final formKey = GlobalKey<FormState>();
    final labelCtrl = TextEditingController(text: 'Home');
    final recipientCtrl = TextEditingController(text: state.userName);
    final lineCtrl = TextEditingController();
    final cityCtrl = TextEditingController();
    final pinCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
            decoration: BoxDecoration(
              color: VeyraColors.surfaceOf(context),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Add Delivery Address',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: labelCtrl,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
                            decoration: _sheetFieldDecoration(
                              context,
                              label: 'Label *',
                              hint: 'Home / Studio',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: recipientCtrl,
                            validator: (v) =>
                                (v == null || v.trim().length < 2)
                                    ? 'Enter recipient name'
                                    : null,
                            decoration: _sheetFieldDecoration(
                              context,
                              label: 'Recipient Name *',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: lineCtrl,
                      validator: (v) => (v == null || v.trim().length < 5)
                          ? 'Enter flat, building & street address.'
                          : null,
                      decoration: _sheetFieldDecoration(
                        context,
                        label: 'Flat / Street Address *',
                        hint: 'e.g. 402 Pearl Residency, Bandra West',
                        icon: Icons.home_outlined,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: cityCtrl,
                            validator: (v) =>
                                (v == null || v.trim().length < 2)
                                    ? 'Enter city & state'
                                    : null,
                            decoration: _sheetFieldDecoration(
                              context,
                              label: 'City & State *',
                              hint: 'Mumbai, MH',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: pinCtrl,
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              if (!RegExp(r'^\d{6}$')
                                  .hasMatch((v ?? '').trim())) {
                                return '6 digits';
                              }
                              return null;
                            },
                            decoration: _sheetFieldDecoration(
                              context,
                              label: 'PIN Code *',
                              hint: '400050',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          if (!formKey.currentState!.validate()) return;
                          state.addAddress(
                            SavedAddress(
                              id: 'addr_${DateTime.now().millisecondsSinceEpoch}',
                              label: labelCtrl.text.trim(),
                              recipientName: recipientCtrl.text.trim(),
                              phone: state.userPhone,
                              addressLine: lineCtrl.text.trim(),
                              cityPin:
                                  '${cityCtrl.text.trim()} ${pinCtrl.text.trim()}',
                            ),
                          );
                          Navigator.of(ctx).pop();
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: VeyraColors.inkOf(context),
                          foregroundColor: VeyraColors.pageBgOf(context),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                        child: const Text('Save Delivery Address'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _openCouponsSheet(BuildContext context, VeyraAppState state) {
    final coupons = const [
      ('GIVI10', '10% off across all handcrafted orders', VeyraColors.irisAccent),
      ('POTTERY15', '15% off Jaipur Blue Pottery & Pan-India ceramics', VeyraColors.jaipurCobalt),
      ('FIRST150', 'Flat ₹150 off first custom order above ₹799', VeyraColors.emeraldJade),
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          decoration: BoxDecoration(
            color: VeyraColors.surfaceOf(context),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('My Coupons & Rewards',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              ...coupons.map(
                (c) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: VeyraColors.softSurfaceOf(context),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: c.$3.withValues(alpha: 0.45)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.$1,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: c.$3,
                                fontSize: 14,
                              ),
                            ),
                            Text(c.$2, style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                      FilledButton.tonal(
                        onPressed: () {
                          state.applyCoupon(c.$1);
                          Navigator.of(ctx).pop();
                          showShoppingBagSheet(context);
                        },
                        child: const Text('Apply'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openHelpSupportSheet(BuildContext context, VeyraAppState state) {
    final formKey = GlobalKey<FormState>();
    final msgCtrl = TextEditingController();
    var selectedTopic = 'Order & Delivery Status';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
            decoration: BoxDecoration(
              color: VeyraColors.surfaceOf(context),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('GIVI 24×7 Buyer Care & Support',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(
                      '• 40% Escrow Protection: Balance unlocks only on safe delivery.\n• 14-Day Easy Exchange / Size Alteration on eligible apparel & crafts.\n• All food kitchens are FSSAI Verified with full allergen & storage labels.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedTopic,
                      isExpanded: true,
                      decoration: _sheetFieldDecoration(
                        context,
                        label: 'Support Topic',
                      ),
                      items: const [
                        'Order & Delivery Status',
                        'Escrow & Refund Query',
                        'FSSAI / Food Safety Inquiry',
                        'Bulk & Wedding Order Help',
                      ]
                          .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) selectedTopic = v;
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: msgCtrl,
                      maxLines: 3,
                      validator: (v) => (v == null || v.trim().length < 8)
                          ? 'Please describe your query (min 8 characters).'
                          : null,
                      decoration: _sheetFieldDecoration(
                        context,
                        label: 'Inquiry Details *',
                        hint: 'Include order ID or specific question...',
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          if (!formKey.currentState!.validate()) return;
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: VeyraColors.emeraldJade,
                              content: Text(
                                '$selectedTopic ticket sent via ${state.userEmail}',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: VeyraColors.inkOf(context),
                          foregroundColor: VeyraColors.pageBgOf(context),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                        child: const Text('Submit Support Ticket'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = VeyraScope.of(context);
    final orders = state.customOrders;
    final followed = state.followedCreators;
    final initial =
        state.userName.isNotEmpty ? state.userName[0].toUpperCase() : 'V';

    return Container(
      decoration: BoxDecoration(gradient: VeyraColors.pageGradientOf(context)),
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Strict Customer Profile Header Card (Never Brand Owner Portrait)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: VeyraColors.softWashOf(context),
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(
                            color: VeyraColors.borderOf(context), width: 1.4),
                        boxShadow: VeyraShadows.softFloat,
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: VeyraColors.createAccentGradient,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  initial,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            state.userName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        Icon(
                                          state.isGmailLinked
                                              ? Icons.verified_rounded
                                              : Icons.mail_outline_rounded,
                                          size: 14,
                                          color: state.isGmailLinked
                                              ? VeyraColors.emeraldJade
                                              : VeyraColors.mutedInkOf(context),
                                        ),
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Text(
                                            state.isGmailLinked
                                                ? 'Gmail Verified • ${state.userEmail}'
                                                : '${state.userEmail.isEmpty ? "No email attached" : state.userEmail} • Unverified',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: state.isGmailLinked
                                                  ? VeyraColors.emeraldJade
                                                  : VeyraColors.mutedInkOf(context),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      'Shopper Account • ${state.userPhone}',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: VeyraColors.mutedInkOf(context),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      _openEditAndGmailDialog(context, state),
                                  icon: const Icon(Icons.edit_outlined, size: 15),
                                  label: const Text('Edit & Link Gmail',
                                      style: TextStyle(fontSize: 12)),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: VeyraColors.inkOf(context),
                                    side: BorderSide(
                                        color: VeyraColors.borderOf(context)),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 11),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: () =>
                                      _openCouponsSheet(context, state),
                                  icon: const Icon(
                                      Icons.account_balance_wallet_outlined,
                                      size: 15),
                                  label: Text(
                                    '₹${state.walletBalanceInr} Wallet',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: VeyraColors.inkOf(context),
                                    foregroundColor:
                                        VeyraColors.pageBgOf(context),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 11),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Shopping App Quick Action Cards
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 2.35,
                      children: [
                        _ShoppingQuickTile(
                          icon: Icons.local_offer_outlined,
                          accent: VeyraColors.roseberryPink,
                          title: 'Coupons & Offers',
                          subtitle: '3 active codes',
                          onTap: () => _openCouponsSheet(context, state),
                        ),
                        _ShoppingQuickTile(
                          icon: Icons.assignment_return_outlined,
                          accent: VeyraColors.emeraldJade,
                          title: 'Returns & Escrow',
                          subtitle: '14-day easy swap',
                          onTap: () {
                            if (orders.isNotEmpty) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      OrderDetailScreen(orderId: orders.first.id),
                                ),
                              );
                            }
                          },
                        ),
                        _ShoppingQuickTile(
                          icon: Icons.payment_rounded,
                          accent: VeyraColors.jaipurCobalt,
                          title: 'Saved UPI / Pay',
                          subtitle: state.defaultUpi,
                          onTap: () => _openEditAndGmailDialog(context, state),
                        ),
                        _ShoppingQuickTile(
                          icon: Icons.support_agent_rounded,
                          accent: VeyraColors.saffronMarigold,
                          title: 'Help & Support',
                          subtitle: '24×7 buyer care',
                          onTap: () => _openHelpSupportSheet(context, state),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Full Shopping App Settings Section
                    Text('Settings', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: VeyraColors.surfaceOf(context),
                        borderRadius: BorderRadius.circular(24),
                        border:
                            Border.all(color: VeyraColors.borderOf(context)),
                        boxShadow: VeyraShadows.softFloat,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: Column(
                          children: [
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              secondary: Icon(
                                state.isDarkMode
                                    ? Icons.dark_mode_rounded
                                    : Icons.light_mode_outlined,
                                color: VeyraColors.accentOf(context),
                              ),
                              title: const Text(
                                'Dark Mode',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 14),
                              ),
                              subtitle: const Text(
                                'Obsidian-plum editorial night palette',
                                style: TextStyle(fontSize: 12),
                              ),
                              value: state.isDarkMode,
                              onChanged: state.toggleDarkMode,
                            ),
                            Divider(
                                height: 1,
                                color: VeyraColors.borderOf(context)),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(
                                Icons.translate_rounded,
                                color: VeyraColors.accentOf(context),
                              ),
                              title: const Text(
                                'Language / भाषा',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 14),
                              ),
                              subtitle: Text(
                                state.language == AppLanguage.en
                                    ? 'English (switch to हिन्दी)'
                                    : 'हिन्दी (switch to English)',
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: OutlinedButton(
                                onPressed: state.toggleLanguage,
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                      color: VeyraColors.borderOf(context)),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                ),
                                child: Text(state.language.code),
                              ),
                            ),
                            Divider(
                                height: 1,
                                color: VeyraColors.borderOf(context)),
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              secondary: const Icon(
                                Icons.notifications_active_outlined,
                                color: VeyraColors.emeraldJade,
                              ),
                              title: const Text(
                                'Order & Delivery Alerts',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 14),
                              ),
                              subtitle: const Text(
                                'SMS, Gmail & WhatsApp shipping updates',
                                style: TextStyle(fontSize: 12),
                              ),
                              value: state.orderAlertsEnabled,
                              onChanged: state.toggleOrderAlerts,
                            ),
                            Divider(
                                height: 1,
                                color: VeyraColors.borderOf(context)),
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              secondary: const Icon(
                                Icons.bolt_rounded,
                                color: VeyraColors.roseberryPink,
                              ),
                              title: const Text(
                                'Seasonal Drops & Releases',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 14),
                              ),
                              subtitle: const Text(
                                'Notify on new Jaipur & food drops',
                                style: TextStyle(fontSize: 12),
                              ),
                              value: state.dropAlertsEnabled,
                              onChanged: state.toggleDropAlerts,
                            ),
                            Divider(
                                height: 1,
                                color: VeyraColors.borderOf(context)),
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              secondary: const Icon(
                                Icons.lock_outline_rounded,
                                color: VeyraColors.jaipurCobalt,
                              ),
                              title: const Text(
                                '2-Step Gmail Verification',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 14),
                              ),
                              subtitle: const Text(
                                'Extra security for escrow & saved UPI',
                                style: TextStyle(fontSize: 12),
                              ),
                              value: state.twoFactorEnabled,
                              onChanged: state.toggleTwoFactor,
                            ),
                            Divider(
                                height: 1,
                                color: VeyraColors.borderOf(context)),
                            SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              secondary: const Icon(
                                Icons.payments_outlined,
                                color: VeyraColors.saffronMarigold,
                              ),
                              title: const Text(
                                'Prefer Pay on Delivery (COD)',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 14),
                              ),
                              subtitle: const Text(
                                'Auto-select COD for ready-to-ship crafts',
                                style: TextStyle(fontSize: 12),
                              ),
                              value: state.codPreferred,
                              onChanged: state.toggleCodPreferred,
                            ),
                            Divider(
                                height: 1,
                                color: VeyraColors.borderOf(context)),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(
                                Icons.storefront_outlined,
                                color: VeyraColors.irisAccent,
                              ),
                              title: const Text(
                                'Open Brand Owner Portal',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 14),
                              ),
                              subtitle: const Text(
                                'Switch if you also manage a maker shop',
                                style: TextStyle(fontSize: 12),
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => state.setRole(AppRole.seller),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: state.signOut,
                        icon: const Icon(Icons.logout_rounded,
                            size: 17, color: VeyraColors.rainbowRed),
                        label: const Text(
                          'Sign Out / Switch Customer or Brand Login',
                          style: TextStyle(
                            color: VeyraColors.rainbowRed,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(
                              color:
                                  VeyraColors.rainbowRed.withValues(alpha: 0.45)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Quick Stats
                    Row(
                      children: [
                        _MiniProfileStat(
                          value: '${orders.length}',
                          label: 'Custom Orders',
                        ),
                        const SizedBox(width: 10),
                        _MiniProfileStat(
                          value: '${followed.length}',
                          label: 'Brands Followed',
                        ),
                        const SizedBox(width: 10),
                        _MiniProfileStat(
                          value: '${state.wishlistIds.length}',
                          label: 'Saved Pieces',
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    Text(
                      'Active Custom Requests',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap any order to quote, chat, pay 40% escrow, track photos or review.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: VeyraColors.mutedInkOf(context),
                            fontSize: 12.5,
                          ),
                    ),
                    const SizedBox(height: 12),
                    ...orders.map(
                      (order) => GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => OrderDetailScreen(orderId: order.id),
                          ),
                        ),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: VeyraColors.surfaceOf(context),
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                                color: VeyraColors.borderOf(context)),
                            boxShadow: VeyraShadows.softFloat,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 16,
                                    height: 16,
                                    decoration: BoxDecoration(
                                      color: order.selectedColor,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: VeyraColors.borderOf(context),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      order.productTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: VeyraColors.softSurfaceOf(context),
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Text(
                                      order.stage.label,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: VeyraColors.accentOf(context),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${order.creatorName} • ${order.selectedSize}${order.personalText.isNotEmpty ? ' • "${order.personalText}"' : ''}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${order.id} • ${order.progressUpdates.length} updates',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: VeyraColors.mutedInkOf(context),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '₹${order.finalTotalInr} →',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: VeyraColors.inkOf(context),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Saved Delivery Addresses
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Saved Delivery Addresses',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => _openAddAddressDialog(context, state),
                          icon: const Icon(Icons.add_rounded, size: 16),
                          label: const Text('Add'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...state.savedAddresses.map(
                      (addr) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: VeyraColors.surfaceOf(context),
                          borderRadius: BorderRadius.circular(20),
                          border:
                              Border.all(color: VeyraColors.borderOf(context)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.location_on_outlined,
                                color: VeyraColors.accentOf(context), size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(addr.label,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13)),
                                  Text('${addr.addressLine}, ${addr.cityPin}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium),
                                ],
                              ),
                            ),
                            if (state.savedAddresses.length > 1)
                              IconButton(
                                icon: Icon(Icons.delete_outline_rounded,
                                    size: 18,
                                    color: VeyraColors.mutedInkOf(context)),
                                onPressed: () => state.removeAddress(addr.id),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    Text(
                      'Brands You Follow',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    if (followed.isEmpty)
                      Text(
                        'Follow independent studios to track their custom drops.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      )
                    else
                      ...followed.map(
                        (c) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                            tileColor: VeyraColors.surfaceOf(context),
                            leading: CircleAvatar(
                              backgroundImage: AssetImage(c.avatarAsset),
                            ),
                            title: Text(c.studioName),
                            subtitle:
                                Text('${c.location} • ${c.deliveryWindowLabel}'),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    CreatorStorefrontScreen(creator: c),
                              ),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 110),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShoppingQuickTile extends StatelessWidget {
  const _ShoppingQuickTile({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: VeyraColors.surfaceOf(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: VeyraColors.borderOf(context)),
          boxShadow: VeyraShadows.softFloat,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 18, color: accent),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontSize: 12.5),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: VeyraColors.mutedInkOf(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniProfileStat extends StatelessWidget {
  const _MiniProfileStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: VeyraColors.surfaceOf(context),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: VeyraColors.borderOf(context)),
        ),
        child: Column(
          children: [
            Text(value, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: VeyraColors.mutedInkOf(context)),
            ),
          ],
        ),
      ),
    );
  }
}
