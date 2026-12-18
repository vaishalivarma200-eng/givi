import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import '../models/veyra_models.dart';
import '../services/web_auth_bridge.dart';
import '../state/veyra_state.dart';
import '../theme/veyra_theme.dart';
import '../widgets/editorial_components.dart';

class AuthLoginScreen extends StatefulWidget {
  const AuthLoginScreen({super.key});

  @override
  State<AuthLoginScreen> createState() => _AuthLoginScreenState();
}

class _AuthLoginScreenState extends State<AuthLoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  AppRole _selectedRole = AppRole.customer;
  bool _isSignUp = false;
  late TextEditingController _nameCtrl;
  late TextEditingController _gmailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _studioNameCtrl;
  late TextEditingController _cityCtrl;
  late TextEditingController _fssaiCtrl;
  VeyraCategory _brandCategory = VeyraCategory.sarees;
  String _brandTurnaround = '5–7 days';
  String? _selectedSellerCreatorId;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _gmailCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
    _studioNameCtrl = TextEditingController();
    _cityCtrl = TextEditingController();
    _fssaiCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _gmailCtrl.dispose();
    _phoneCtrl.dispose();
    _studioNameCtrl.dispose();
    _cityCtrl.dispose();
    _fssaiCtrl.dispose();
    super.dispose();
  }

  InputDecoration _formDecoration({
    required BuildContext context,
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

  bool _busyAuth = false;

  Creator? _buildNewCreatorIfSellerSignUp(String ownerName) {
    if (_selectedRole != AppRole.seller || !_isSignUp) return null;
    final studioName = _studioNameCtrl.text.trim();
    final city = _cityCtrl.text.trim();
    if (studioName.length < 2 || city.length < 2) return null;
    final handleBase =
        studioName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    final daysParts = RegExp(r'\d+')
        .allMatches(_brandTurnaround)
        .map((m) => int.parse(m.group(0)!))
        .toList();
    final minDays = daysParts.isNotEmpty ? daysParts.first : 5;
    final maxDays = daysParts.length > 1 ? daysParts[1] : minDays + 3;
    final fssaiNumber = _fssaiCtrl.text.trim();
    final id = 'c_custom_${DateTime.now().millisecondsSinceEpoch}';
    final slug = studioName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    return Creator(
      id: id,
      slug: slug,
      name: ownerName,
      studioName: studioName,
      craftType: _brandCategory.fullLabel,
      tagline: 'Made-to-order ${_brandCategory.shortLabel} from $city',
      bio:
          'Independent studio founded by $ownerName in $city, crafting custom ${_brandCategory.shortLabel.toLowerCase()} pieces on GIVI.',
      location: city,
      teamSummary: 'Independent studio',
      instagramHandle: '@${handleBase.isEmpty ? 'givistudio' : handleBase}',
      avatarAsset: _brandCategory.previewAsset,
      coverAsset: _brandCategory.previewAsset,
      specialties: [_brandCategory],
      rating: 5.0,
      reviewCount: 1,
      followersCount: 120,
      completedOrders: 0,
      priceFromInr: 799,
      minDeliveryDays: minDays,
      maxDeliveryDays: maxDays,
      monthlyCapacity: 60,
      acceptsCustomOrders: true,
      customTurnaround: '$minDays–$maxDays days',
      isFeatured: true,
      verificationLevel: VerificationLevel.basic,
      foodCompliance: _brandCategory == VeyraCategory.foods
          ? FoodComplianceInfo(
              fssaiLicenseNumber: fssaiNumber,
              fssaiLicenseType: 'State License • Active',
              ingredients:
                  'Small-batch artisanal kitchen ingredients; full label provided per batch.',
              allergenInfo:
                  'Prepared in a kitchen handling nuts, dairy & gluten; custom allergen-free batches available.',
              shelfLife: '14–90 days (batch dated on dispatch)',
              storageDetails:
                  'Store in cool dry airtight container away from moisture.',
            )
          : null,
    );
  }

  Future<void> _launchRealGoogleOAuth(
    VeyraAppState state,
    String clientId, {
    VoidCallback? closeSheet,
    void Function(String msg)? onError,
  }) async {
    try {
      setState(() => _busyAuth = true);
      final accessToken = await requestGoogleAccessToken(clientId);
      final newCreator = _buildNewCreatorIfSellerSignUp(
        _nameCtrl.text.trim().isEmpty ? 'Studio Owner' : _nameCtrl.text.trim(),
      );
      final bundle = await state.api.signInWithGoogleToken(
        accessToken: accessToken,
        role: _selectedRole,
        phone: _phoneCtrl.text.trim(),
        sellerCreatorId:
            newCreator?.id ?? _selectedSellerCreatorId ?? state.creators.first.id,
        newCreator: newCreator,
      );
      if (closeSheet != null) closeSheet();
      state.applySessionBundle(bundle);
    } catch (e) {
      final msg = e.toString();
      if (onError != null) {
        onError(msg);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: VeyraColors.rainbowRed,
            content: Text(msg, style: const TextStyle(color: Colors.white)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busyAuth = false);
    }
  }

  Future<void> _openGoogleAccountPicker(VeyraAppState state) async {
    final configuredClientId =
        state.backendHealth?.googleClientId ?? readMetaGoogleClientId();
    if (configuredClientId != null &&
        configuredClientId.endsWith('.apps.googleusercontent.com') &&
        state.isBackendConnected) {
      await _launchRealGoogleOAuth(state, configuredClientId);
      return;
    }

    if (!mounted) return;
    final modalFormKey = GlobalKey<FormState>();
    final customGmailCtrl = TextEditingController(text: _gmailCtrl.text.trim());
    final pickerNameCtrl = TextEditingController(text: _nameCtrl.text.trim());
    final otpCtrl = TextEditingController();
    final clientIdCtrl =
        TextEditingController(text: configuredClientId ?? '');
    bool otpSent = false;
    bool sending = false;
    bool showOAuthSetup = false;
    String? statusBanner;
    String? errorBanner;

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
                  key: modalFormKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _GoogleCircleMark(),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Verify & Attach Gmail Account',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      Text(
                        state.isBackendConnected
                            ? 'Verify your @gmail.com via backend 6-digit OTP or connect your Google OAuth Client ID.'
                            : 'Backend server offline (start backend/server.mjs on port 8787 for real Gmail OAuth & OTP).',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: pickerNameCtrl,
                        textCapitalization: TextCapitalization.words,
                        validator: (v) {
                          if (v == null || v.trim().length < 2) {
                            return 'Please enter at least 2 characters.';
                          }
                          return null;
                        },
                        decoration: _formDecoration(
                          context: context,
                          label: _selectedRole == AppRole.customer
                              ? 'Full Name *'
                              : 'Brand / Owner Name *',
                          hint: 'e.g. Ananya Verma',
                          icon: Icons.person_outline_rounded,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: customGmailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) {
                          final val = (v ?? '').trim();
                          if (!RegExp(r'^[^@\s]+@gmail\.com$',
                                  caseSensitive: false)
                              .hasMatch(val)) {
                            return 'Please enter a valid @gmail.com address.';
                          }
                          return null;
                        },
                        decoration: _formDecoration(
                          context: context,
                          label: 'Gmail Address *',
                          hint: 'yourname@gmail.com',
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
                              return 'Enter the 6-digit verification code.';
                            }
                            return null;
                          },
                          decoration: _formDecoration(
                            context: context,
                            label: '6-Digit Verification Code *',
                            hint: 'Enter 6-digit OTP',
                            icon: Icons.pin_outlined,
                          ),
                        ),
                      ],
                      if (statusBanner != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: VeyraColors.jadeSoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            statusBanner!,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: VeyraColors.emeraldJade,
                            ),
                          ),
                        ),
                      ],
                      if (errorBanner != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color:
                                VeyraColors.rainbowRed.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            errorBanner!,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: VeyraColors.rainbowRed,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: sending
                              ? null
                              : () async {
                                  if (!modalFormKey.currentState!.validate()) {
                                    return;
                                  }
                                  final email = customGmailCtrl.text.trim();
                                  final name = pickerNameCtrl.text.trim();
                                  if (!state.isBackendConnected) {
                                    setModalState(() {
                                      errorBanner =
                                          'Backend server (127.0.0.1:8787) is unreachable. Start "node backend/server.mjs" to verify Gmail.';
                                    });
                                    return;
                                  }
                                  setModalState(() {
                                    sending = true;
                                    errorBanner = null;
                                  });
                                  try {
                                    if (!otpSent) {
                                      final res =
                                          await state.api.requestGmailOtp(
                                        email: email,
                                        name: name,
                                      );
                                      setModalState(() {
                                        otpSent = true;
                                        sending = false;
                                        statusBanner = res.deliveryMode ==
                                                'gmail_smtp'
                                            ? res.message
                                            : '${res.message} Sandbox OTP: ${res.devOtp}';
                                      });
                                    } else {
                                      final newCreator =
                                          _buildNewCreatorIfSellerSignUp(name);
                                      final bundle =
                                          await state.api.verifyGmailOtp(
                                        email: email,
                                        code: otpCtrl.text.trim(),
                                        role: _selectedRole,
                                        name: name,
                                        phone: _phoneCtrl.text.trim(),
                                        sellerCreatorId: newCreator?.id ??
                                            _selectedSellerCreatorId ??
                                            state.creators.first.id,
                                        newCreator: newCreator,
                                      );
                                      if (!ctx.mounted) return;
                                      Navigator.of(ctx).pop();
                                      state.applySessionBundle(bundle);
                                    }
                                  } catch (e) {
                                    setModalState(() {
                                      sending = false;
                                      errorBanner = e.toString();
                                    });
                                  }
                                },
                          icon: Icon(
                            otpSent
                                ? Icons.verified_user_outlined
                                : Icons.send_rounded,
                            size: 17,
                          ),
                          label: Text(
                            sending
                                ? 'Processing...'
                                : (otpSent
                                    ? 'Verify OTP & Attach Gmail'
                                    : 'Send 6-Digit Verification Code'),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: VeyraColors.inkOf(context),
                            foregroundColor: VeyraColors.pageBgOf(context),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Center(
                        child: TextButton.icon(
                          onPressed: () => setModalState(
                              () => showOAuthSetup = !showOAuthSetup),
                          icon: const Icon(Icons.key_outlined, size: 16),
                          label: Text(
                            showOAuthSetup
                                ? 'Hide Google OAuth Setup'
                                : 'Connect Google OAuth Client ID (1-Tap Popup)',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                      if (showOAuthSetup) ...[
                        const SizedBox(height: 8),
                        TextField(
                          controller: clientIdCtrl,
                          decoration: _formDecoration(
                            context: context,
                            label: 'Google Web Client ID',
                            hint: '12345-abc.apps.googleusercontent.com',
                            icon: Icons.vpn_key_outlined,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: sending
                                ? null
                                : () async {
                                    final cid = clientIdCtrl.text.trim();
                                    if (!cid
                                        .endsWith('.apps.googleusercontent.com')) {
                                      setModalState(() => errorBanner =
                                          'Enter a valid Google Web Client ID ending in .apps.googleusercontent.com');
                                      return;
                                    }
                                    try {
                                      await state.api.saveGoogleClientId(cid);
                                      await state.refreshBackendHealth();
                                      if (!ctx.mounted) return;
                                      await _launchRealGoogleOAuth(
                                        state,
                                        cid,
                                        closeSheet: () {
                                          if (ctx.mounted) {
                                            Navigator.of(ctx).pop();
                                          }
                                        },
                                        onError: (msg) => setModalState(
                                            () => errorBanner = msg),
                                      );
                                    } catch (e) {
                                      setModalState(
                                          () => errorBanner = e.toString());
                                    }
                                  },
                            child: const Text('Save Client ID & Open Google Popup'),
                          ),
                        ),
                      ],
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

  Future<void> _submitManualLogin(VeyraAppState state) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final email = _gmailCtrl.text.trim();
    final name = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final newCreator = _buildNewCreatorIfSellerSignUp(name);

    if (state.isBackendConnected) {
      try {
        setState(() => _busyAuth = true);
        final bundle = await state.api.createEmailSession(
          email: email,
          name: name,
          role: _selectedRole,
          phone: phone,
          sellerCreatorId: newCreator?.id ??
              _selectedSellerCreatorId ??
              state.creators.first.id,
          newCreator: newCreator,
        );
        state.applySessionBundle(bundle);
        return;
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              backgroundColor: VeyraColors.rainbowRed,
              content: Text(e.toString(),
                  style: const TextStyle(color: Colors.white)),
            ),
          );
        }
        return;
      } finally {
        if (mounted) setState(() => _busyAuth = false);
      }
    }

    String? creatorId = _selectedSellerCreatorId ?? state.creators.first.id;
    if (newCreator != null) {
      final created = state.registerAutoGeneratedMakerPage(
        ownerName: newCreator.name,
        studioName: newCreator.studioName,
        craftType: newCreator.craftType,
        city: newCreator.location,
        instagramHandle: newCreator.instagramHandle,
        tagline: newCreator.tagline,
        story: newCreator.bio,
        primaryCategory: newCreator.specialties.first,
        priceFromInr: newCreator.priceFromInr,
        minDays: newCreator.minDeliveryDays,
        maxDays: newCreator.maxDeliveryDays,
        monthlyCapacity: newCreator.monthlyCapacity,
        foodCompliance: newCreator.foodCompliance,
      );
      creatorId = created.id;
    }

    state.loginWithAccount(
      role: _selectedRole,
      email: email,
      name: name,
      phone: phone,
      gmailLinked: false,
      sellerCreatorId: creatorId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = VeyraScope.of(context);
    final isCustomer = _selectedRole == AppRole.customer;
    final activeCreatorId = _selectedSellerCreatorId ?? state.creators.first.id;

    return Scaffold(
      backgroundColor: VeyraColors.pageBgOf(context),
      body: Container(
        decoration: BoxDecoration(gradient: VeyraColors.pageGradientOf(context)),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const VeyraBrandMark(),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Toggle Dark Mode',
                          onPressed: () => state.toggleDarkMode(),
                          icon: Icon(
                            state.isDarkMode
                                ? Icons.light_mode_rounded
                                : Icons.dark_mode_outlined,
                            color: VeyraColors.accentOf(context),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 11, vertical: 5),
                      decoration: BoxDecoration(
                        gradient: VeyraColors.flashDealGradient,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: const Text(
                        'GIVI STUDIO & MARKETPLACE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Welcome to GIVI',
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: 38,
                        fontWeight: FontWeight.w600,
                        height: 1.05,
                        color: VeyraColors.inkOf(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Are you shopping for handmade crafts & custom foods, or signing in as a Brand / Maker Owner?',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: VeyraColors.secondaryInkOf(context),
                          ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: state.isBackendConnected
                            ? VeyraColors.jadeSoft
                            : VeyraColors.softSurfaceOf(context),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: state.isBackendConnected
                              ? VeyraColors.emeraldJade.withValues(alpha: 0.4)
                              : VeyraColors.borderOf(context),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            state.isBackendConnected
                                ? Icons.cloud_done_outlined
                                : Icons.cloud_off_outlined,
                            size: 16,
                            color: state.isBackendConnected
                                ? VeyraColors.emeraldJade
                                : VeyraColors.mutedInkOf(context),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              state.isBackendConnected
                                  ? (state.backendHealth
                                              ?.googleOAuthConfigured ==
                                          true
                                      ? 'Backend SQLite Active • Google OAuth Ready'
                                      : 'Backend SQLite Active • Gmail OTP Ready')
                                  : 'Local Demo Mode • Start backend/server.mjs for real Gmail',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: state.isBackendConnected
                                    ? VeyraColors.emeraldJade
                                    : VeyraColors.mutedInkOf(context),
                              ),
                            ),
                          ),
                          if (!state.isBackendConnected)
                            TextButton(
                              onPressed: () => state.refreshBackendHealth(),
                              style: TextButton.styleFrom(
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                              ),
                              child: const Text('Retry',
                                  style: TextStyle(fontSize: 11)),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Separate Customer vs Brand Owner Selector Cards
                    Row(
                      children: [
                        Expanded(
                          child: _RoleChoiceCard(
                            title: 'I’m a Customer',
                            subtitle: 'Shop, customize & track',
                            icon: Icons.shopping_bag_outlined,
                            accent: VeyraColors.irisAccent,
                            selected: isCustomer,
                            onTap: () => setState(() {
                              _selectedRole = AppRole.customer;
                            }),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _RoleChoiceCard(
                            title: 'I’m a Brand Owner',
                            subtitle: 'Storefront, quotes & FSSAI',
                            icon: Icons.storefront_outlined,
                            accent: VeyraColors.roseberryPink,
                            selected: !isCustomer,
                            onTap: () => setState(() {
                              _selectedRole = AppRole.seller;
                            }),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Main Login Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: VeyraColors.surfaceOf(context),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: isCustomer
                              ? VeyraColors.irisAccent.withValues(alpha: 0.35)
                              : VeyraColors.roseberryPink.withValues(alpha: 0.45),
                          width: 1.5,
                        ),
                        boxShadow: VeyraShadows.softFloat,
                      ),
                      child: Form(
                        key: _formKey,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    isCustomer
                                        ? (_isSignUp
                                            ? 'Create Shopper Account'
                                            : 'Customer Sign In')
                                        : (_isSignUp
                                            ? 'Register Your Craft Brand'
                                            : 'Brand Owner Sign In'),
                                    style: Theme.of(context).textTheme.titleLarge,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      setState(() => _isSignUp = !_isSignUp),
                                  child: Text(
                                    _isSignUp
                                        ? 'Existing user? Sign in'
                                        : 'New? Create account',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            // Continue with Google / Verify Gmail Button
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: _busyAuth
                                    ? null
                                    : () => _openGoogleAccountPicker(state),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor:
                                      VeyraColors.softSurfaceOf(context),
                                  foregroundColor: VeyraColors.inkOf(context),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 14, horizontal: 16),
                                  side: BorderSide(
                                    color: VeyraColors.borderOf(context),
                                    width: 1.4,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _GoogleCircleMark(),
                                    const SizedBox(width: 10),
                                    Flexible(
                                      child: Text(
                                        isCustomer
                                            ? 'Continue with Google (Link Gmail)'
                                            : 'Brand Login with Google (Gmail)',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                    child: Divider(
                                        color: VeyraColors.borderOf(context))),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                  child: Text(
                                    'OR COMPLETE ACCOUNT FORM',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.0,
                                      color: VeyraColors.mutedInkOf(context),
                                    ),
                                  ),
                                ),
                                Expanded(
                                    child: Divider(
                                        color: VeyraColors.borderOf(context))),
                              ],
                            ),
                            const SizedBox(height: 12),

                            if (!isCustomer && !_isSignUp) ...[
                              Text(
                                'Select Your Brand Storefront',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: VeyraColors.mutedInkOf(context),
                                ),
                              ),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                initialValue: activeCreatorId,
                                isExpanded: true,
                                decoration: _formDecoration(
                                  context: context,
                                  label: 'Registered Studio',
                                ),
                                items: state.creators
                                    .map(
                                      (c) => DropdownMenuItem(
                                        value: c.id,
                                        child: Text(
                                          '${c.studioName} (${c.cityShort})',
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(
                                        () => _selectedSellerCreatorId = v);
                                  }
                                },
                              ),
                              const SizedBox(height: 12),
                            ],

                            if (!isCustomer && _isSignUp) ...[
                              Text(
                                'Studio & Craft Details',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: VeyraColors.mutedInkOf(context),
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _studioNameCtrl,
                                textCapitalization: TextCapitalization.words,
                                validator: (v) {
                                  if (v == null || v.trim().length < 2) {
                                    return 'Enter your studio or brand name.';
                                  }
                                  return null;
                                },
                                decoration: _formDecoration(
                                  context: context,
                                  label: 'Studio / Brand Name *',
                                  hint: 'e.g. Kalagram Blue Pottery',
                                  icon: Icons.storefront_outlined,
                                ),
                              ),
                              const SizedBox(height: 10),
                              DropdownButtonFormField<VeyraCategory>(
                                initialValue: _brandCategory,
                                isExpanded: true,
                                decoration: _formDecoration(
                                  context: context,
                                  label: 'Primary Craft / Food Category *',
                                  icon: Icons.category_outlined,
                                ),
                                items: VeyraCategory.values
                                    .map(
                                      (cat) => DropdownMenuItem(
                                        value: cat,
                                        child: Text(
                                          cat.fullLabel,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (cat) {
                                  if (cat != null) {
                                    setState(() => _brandCategory = cat);
                                  }
                                },
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _cityCtrl,
                                      textCapitalization:
                                          TextCapitalization.words,
                                      validator: (v) {
                                        if (v == null || v.trim().length < 2) {
                                          return 'Required';
                                        }
                                        return null;
                                      },
                                      decoration: _formDecoration(
                                        context: context,
                                        label: 'City, State *',
                                        hint: 'Jaipur, RJ',
                                        icon: Icons.location_city_outlined,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: DropdownButtonFormField<String>(
                                      initialValue: _brandTurnaround,
                                      isExpanded: true,
                                      decoration: _formDecoration(
                                        context: context,
                                        label: 'Turnaround',
                                      ),
                                      items: const [
                                        '2–4 days',
                                        '5–7 days',
                                        '7–10 days',
                                        '14–21 days',
                                      ]
                                          .map(
                                            (d) => DropdownMenuItem(
                                              value: d,
                                              child: Text(d,
                                                  style: const TextStyle(
                                                      fontSize: 13)),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: (val) {
                                        if (val != null) {
                                          setState(
                                              () => _brandTurnaround = val);
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              if (_brandCategory == VeyraCategory.foods) ...[
                                const SizedBox(height: 10),
                                TextFormField(
                                  controller: _fssaiCtrl,
                                  keyboardType: TextInputType.number,
                                  validator: (v) {
                                    final digits = (v ?? '')
                                        .replaceAll(RegExp(r'\s+'), '');
                                    if (!RegExp(r'^\d{14}$').hasMatch(digits)) {
                                      return 'Enter valid 14-digit FSSAI license no.';
                                    }
                                    return null;
                                  },
                                  decoration: _formDecoration(
                                    context: context,
                                    label: '14-Digit FSSAI License Number *',
                                    hint: 'e.g. 22726108000492',
                                    icon: Icons.verified_outlined,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                            ],

                            TextFormField(
                              controller: _nameCtrl,
                              textCapitalization: TextCapitalization.words,
                              validator: (v) {
                                if (v == null || v.trim().length < 2) {
                                  return 'Please enter at least 2 characters.';
                                }
                                return null;
                              },
                              decoration: _formDecoration(
                                context: context,
                                label:
                                    isCustomer ? 'Full Name *' : 'Owner Name *',
                                hint: 'e.g. Ananya Sharma',
                                icon: Icons.person_outline_rounded,
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _gmailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              validator: (v) {
                                final val = (v ?? '').trim();
                                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                    .hasMatch(val)) {
                                  return 'Enter a valid Gmail or email address.';
                                }
                                return null;
                              },
                              decoration: _formDecoration(
                                context: context,
                                label: 'Gmail / Email Address *',
                                hint: 'name@gmail.com',
                                icon: Icons.mail_outline_rounded,
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _phoneCtrl,
                              keyboardType: TextInputType.phone,
                              validator: (v) {
                                final raw = (v ?? '').trim();
                                if (!_isSignUp && raw.isEmpty) return null;
                                final digits = raw
                                    .replaceFirst(RegExp(r'^\+?91'), '')
                                    .replaceAll(RegExp(r'[\s\-]'), '');
                                if (!RegExp(r'^[6-9]\d{9}$').hasMatch(digits)) {
                                  return 'Enter a valid 10-digit Indian mobile number.';
                                }
                                return null;
                              },
                              decoration: _formDecoration(
                                context: context,
                                label: _isSignUp
                                    ? 'Mobile Number (10 digits) *'
                                    : 'Mobile Number (Optional OTP)',
                                hint: '+91 98XXXXXXXX',
                                icon: Icons.phone_outlined,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: _busyAuth
                                    ? null
                                    : () => _submitManualLogin(state),
                                style: FilledButton.styleFrom(
                                  backgroundColor: isCustomer
                                      ? VeyraColors.irisAccent
                                      : VeyraColors.roseberryPink,
                                  foregroundColor: Colors.white,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 15),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                ),
                                child: Text(
                                  isCustomer
                                      ? (_isSignUp
                                          ? 'Create Customer Account'
                                          : 'Sign In & Start Shopping')
                                      : (_isSignUp
                                          ? 'Register Studio & Open Portal'
                                          : 'Enter Brand Owner Studio'),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: TextButton(
                        onPressed: () => state.loginWithAccount(
                          role: AppRole.customer,
                          email: 'guest.shopper@gmail.com',
                          name: 'Guest Shopper',
                          gmailLinked: false,
                        ),
                        child: Text(
                          'Continue as Guest Shopper',
                          style: TextStyle(
                            color: VeyraColors.mutedInkOf(context),
                            fontWeight: FontWeight.w600,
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
      ),
    );
  }
}

class _RoleChoiceCard extends StatelessWidget {
  const _RoleChoiceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: VeyraColors.isDark(context) ? 0.24 : 0.12)
              : VeyraColors.surfaceOf(context),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? accent : VeyraColors.borderOf(context),
            width: selected ? 2.2 : 1.2,
          ),
          boxShadow: selected ? VeyraShadows.softFloat : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: selected ? accent : VeyraColors.softSurfaceOf(context),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: selected ? Colors.white : accent,
                  ),
                ),
                const Spacer(),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 18,
                  color: selected ? accent : VeyraColors.mutedInkOf(context),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontSize: 13.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: VeyraColors.mutedInkOf(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoogleCircleMark extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: VeyraColors.borderOf(context)),
      ),
      alignment: Alignment.center,
      child: const Text(
        'G',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w900,
          color: Color(0xFF4285F4),
        ),
      ),
    );
  }
}
