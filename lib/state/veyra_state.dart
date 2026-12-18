import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../data/veyra_data.dart';
import '../data/veyra_l10n.dart';
import '../models/veyra_models.dart';
import '../services/veyra_api.dart';
import '../services/web_auth_bridge.dart';

class VeyraAppState extends ChangeNotifier {
  VeyraAppState({
    bool initialAuthenticated = false,
    VeyraApiClient? apiClient,
  })  : _isAuthenticated = initialAuthenticated,
        _api = apiClient ?? VeyraApiClient() {
    if (!initialAuthenticated) {
      unawaited(bootstrapBackendSession());
    } else {
      unawaited(refreshBackendHealth());
    }
  }

  final VeyraApiClient _api;
  String? _authToken;
  BackendHealth? _backendHealth;
  String? _userAvatarUrl;
  bool _isAuthenticated;
  int _currentTabIndex = 0;
  AppRole _role = AppRole.customer;
  AppLanguage _language = AppLanguage.en;
  bool _isDarkMode = false;

  String _userName = 'GIVI Shopper';
  String _userEmail = '';
  String _userPhone = '+91 98201 44120';
  bool _isGmailLinked = false;
  String _defaultUpi = 'shopper@okicici';
  final int _walletBalanceInr = 450;

  bool _orderAlertsEnabled = true;
  bool _dropAlertsEnabled = true;
  bool _twoFactorEnabled = true;
  bool _codPreferred = false;

  VeyraCategory? _exploreCategory;
  String _exploreSearchQuery = '';
  String? _exploreCityFilter;

  final List<Creator> _creators = List<Creator>.from(VeyraData.creators);
  final List<VeyraProduct> _products = List<VeyraProduct>.from(VeyraData.products);
  final Map<String, List<ProductReview>> _addedReviewsByProductId = {};
  final List<BagItem> _bagItems = [];
  String _appliedCoupon = '';
  bool _giftWrapSelected = false;
  VeyraProduct? _draggingProduct;

  final Set<String> _wishlistIds = {'p1', 'p_narmada_1', 'p2', 'p_bluepot_1'};
  final Set<String> _followedCreatorIds = {'c1', 'c_narmada', 'c_neerja', 'c2'};
  final List<String> _compareCreatorIds = ['c_narmada', 'c_neerja'];

  String _activeSellerCreatorId = 'c_narmada';
  bool _sellerPhoneVerified = true;
  int _sellerStorefrontViews = 1420;

  final List<SavedAddress> _savedAddresses = [
    const SavedAddress(
      id: 'addr1',
      label: 'Home • Mumbai',
      recipientName: 'Aanya Verma',
      phone: '+91 98201 44120',
      addressLine: '402 Pearl Residency, Bandra West',
      cityPin: 'Mumbai, MH 400050',
    ),
    const SavedAddress(
      id: 'addr2',
      label: 'Studio • Jaipur',
      recipientName: 'Aanya Verma',
      phone: '+91 98201 44120',
      addressLine: '18 C-Scheme, Near Central Park',
      cityPin: 'Jaipur, RJ 302001',
    ),
  ];

  final List<CustomOrderRequest> _customOrders = [
    CustomOrderRequest(
      id: 'ORD-9041',
      productTitle: 'Custom Maheshwari Cotton-Silk Saree',
      creatorId: 'c_narmada',
      creatorName: 'Narmada Looms',
      category: VeyraCategory.sarees,
      selectedColor: const Color(0xFFD5C4F7),
      selectedSize: '6.3m (With Blouse Piece)',
      personalText: 'Aanya',
      ideaDescription:
          'Mist lavender body with champagne-gold reversible chatai border and silver zari.',
      specialInstructions: 'Please send a loom swatch photo before final weaving.',
      referenceLabels: ['Reversible Chatai', 'Silver Zari (+₹800)'],
      selectedAddOns: ['Copper / Silver Zari (+₹800)', 'Fall & Pico (+₹150)'],
      estimatedPriceInr: 4150,
      budgetInr: 4500,
      deadlineLabel: '10 Jan 2027',
      stage: OrderStage.inMaking,
      createdAt: DateTime(2026, 12, 14),
      advancePaidInr: 1660,
      paymentMethodLabel: 'UPI Escrow (40% Advance)',
      deliveryAddress: '402 Pearl Residency, Bandra West, Mumbai 400050',
      quote: OrderQuote(
        quotedPriceInr: 4150,
        advanceAmountInr: 1660,
        deliveryDays: 21,
        makerMessage:
            'Namaste! Lavender yarn dyed and reversible chatai warp is ready on our Narmada loom.',
        createdAt: DateTime(2026, 12, 14),
      ),
      messages: const [
        ChatMessage(
          id: 'm1',
          senderRole: AppRole.customer,
          senderName: 'Aanya',
          body: 'Can we keep the body shade soft lilac with silver zari on the border?',
          timestampLabel: 'Dec 14 • 11:20 AM',
        ),
        ChatMessage(
          id: 'm2',
          senderRole: AppRole.seller,
          senderName: 'Narmada Looms',
          body: 'Yes! Quoted ₹4,150 including silver zari & fall-pico. Will share yarn photo first.',
          timestampLabel: 'Dec 14 • 2:10 PM',
          proposedPriceInr: 4150,
        ),
      ],
      progressUpdates: const [
        OrderProgressUpdate(
          id: 'pu1',
          stage: OrderStage.advancePaid,
          note: '40% advance (₹1,660) secured in GIVI Escrow.',
          timestampLabel: 'Dec 14 • 4:05 PM',
        ),
        OrderProgressUpdate(
          id: 'pu2',
          stage: OrderStage.inMaking,
          note: 'Yarn dyed in mist lavender & warped on Pit Loom #4. Progress photo attached!',
          timestampLabel: 'Dec 16 • 10:30 AM',
          photoAsset: 'assets/images/custom_saree.jpg',
        ),
      ],
    ),
    CustomOrderRequest(
      id: 'ORD-9052',
      productTitle: 'Custom Palette Crochet Tote & Potli',
      creatorId: 'c_crochet',
      creatorName: 'Crochet Corner',
      category: VeyraCategory.crochet,
      selectedColor: const Color(0xFFCBB6F8),
      selectedSize: 'Medium',
      personalText: 'Riya + V',
      ideaDescription: '3-colour pastel lavender, cream & sage palette with cotton lining.',
      specialInstructions: 'Gift wrap with handwritten card for wedding favor.',
      referenceLabels: ['3 Yarn Shades', 'Name Embroidery (+₹100)'],
      selectedAddOns: ['Name / Initial Embroidery (+₹100)', 'Soft Cotton Inner Lining (+₹120)'],
      estimatedPriceInr: 670,
      budgetInr: 750,
      deadlineLabel: '28 Dec 2026',
      stage: OrderStage.quoted,
      createdAt: DateTime(2026, 12, 16),
      quote: OrderQuote(
        quotedPriceInr: 650,
        advanceAmountInr: 260,
        deliveryDays: 7,
        makerMessage:
            'All 3 pastel yarns are in stock in Pune! Sending a slight discount at ₹650.',
        createdAt: DateTime(2026, 12, 16),
      ),
      messages: const [
        ChatMessage(
          id: 'm3',
          senderRole: AppRole.seller,
          senderName: 'Crochet Corner',
          body: 'Hi! Quoted ₹650 total with embroidery & cotton lining. Ready once you pay 40% advance.',
          timestampLabel: 'Dec 16 • 6:45 PM',
          proposedPriceInr: 650,
        ),
      ],
    ),
    CustomOrderRequest(
      id: 'ORD-8994',
      productTitle: 'Wildflower Hand-Painted Saree',
      creatorId: 'c1',
      creatorName: 'Studio Aarohi',
      category: VeyraCategory.sarees,
      selectedColor: const Color(0xFFD5C4F7),
      selectedSize: 'Pre-Draped Saree',
      personalText: 'Aanya',
      ideaDescription: 'Lavender wildflower border with pearl scalloped edging.',
      specialInstructions: 'Shipped via express courier.',
      referenceLabels: ['Sketch Approved'],
      estimatedPriceInr: 6499,
      stage: OrderStage.delivered,
      createdAt: DateTime(2026, 12, 2),
      advancePaidInr: 6499,
      paymentMethodLabel: 'UPI Escrow Released',
      deliveryAddress: '402 Pearl Residency, Bandra West, Mumbai 400050',
      trackingCode: 'SR-IN-8841209',
      progressUpdates: const [
        OrderProgressUpdate(
          id: 'pu3',
          stage: OrderStage.inMaking,
          note: 'Botanical petals painted onto pure organza.',
          timestampLabel: 'Dec 5',
          photoAsset: 'assets/images/custom_saree.jpg',
        ),
        OrderProgressUpdate(
          id: 'pu4',
          stage: OrderStage.shipped,
          note: 'Shipped via Shiprocket • Tracking #SR-IN-8841209',
          timestampLabel: 'Dec 10',
        ),
        OrderProgressUpdate(
          id: 'pu5',
          stage: OrderStage.delivered,
          note: 'Delivered & signed! Escrow balance released to Studio Aarohi.',
          timestampLabel: 'Dec 12',
        ),
      ],
    ),
  ];

  final List<VeyraNotification> _notifications = [
    const VeyraNotification(
      id: 'n1',
      title: 'Narmada Looms shared a loom progress photo',
      body: 'Pit Loom #4 warped in mist lavender—tap Order Tracking to view.',
      timeAgo: '14m ago',
      unread: true,
    ),
    const VeyraNotification(
      id: 'n2',
      title: 'Quote received from Crochet Corner (₹650)',
      body: 'Pay 40% advance (₹260) via UPI Escrow to lock your slot.',
      timeAgo: '2h ago',
      unread: true,
    ),
    const VeyraNotification(
      id: 'n3',
      title: 'Order #ORD-8994 delivered!',
      body: 'Leave a verified purchase review with photos for Studio Aarohi.',
      timeAgo: '1d ago',
      unread: false,
    ),
  ];

  VeyraApiClient get api => _api;
  String? get authToken => _authToken;
  BackendHealth? get backendHealth => _backendHealth;
  bool get isBackendConnected => _backendHealth?.ok ?? false;
  String? get userAvatarUrl => _userAvatarUrl;
  bool get isAuthenticated => _isAuthenticated;
  String get userName => _userName;
  String get userEmail => _userEmail;
  String get userPhone => _userPhone;
  bool get isGmailLinked => _isGmailLinked;
  String get defaultUpi => _defaultUpi;
  int get walletBalanceInr => _walletBalanceInr;
  bool get orderAlertsEnabled => _orderAlertsEnabled;
  bool get dropAlertsEnabled => _dropAlertsEnabled;
  bool get twoFactorEnabled => _twoFactorEnabled;
  bool get codPreferred => _codPreferred;

  int get currentTabIndex => _currentTabIndex;
  AppRole get role => _role;
  AppLanguage get language => _language;
  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  VeyraCategory? get exploreCategory => _exploreCategory;
  String get exploreSearchQuery => _exploreSearchQuery;
  String? get exploreCityFilter => _exploreCityFilter;

  List<Creator> get creators => List.unmodifiable(_creators);
  List<VeyraProduct> get products => List.unmodifiable(_products);
  Set<String> get wishlistIds => _wishlistIds;
  Set<String> get followedCreatorIds => _followedCreatorIds;
  List<String> get compareCreatorIds => List.unmodifiable(_compareCreatorIds);
  List<SavedAddress> get savedAddresses => List.unmodifiable(_savedAddresses);
  List<CustomOrderRequest> get customOrders => List.unmodifiable(_customOrders);
  List<BagItem> get bagItems => List.unmodifiable(_bagItems);
  int get bagCount => _bagItems.fold(0, (sum, item) => sum + item.quantity);
  String get appliedCoupon => _appliedCoupon;
  bool get giftWrapSelected => _giftWrapSelected;
  VeyraProduct? get draggingProduct => _draggingProduct;

  int get bagMrpTotalInr =>
      _bagItems.fold(0, (sum, item) => sum + (item.product.mrpInr * item.quantity));

  int get bagSubtotalInr =>
      _bagItems.fold(0, (sum, item) => sum + item.lineTotalInr);

  int get giftWrapFeeInr => (_giftWrapSelected && _bagItems.isNotEmpty) ? 79 : 0;

  int get bagDiscountInr {
    final sub = bagSubtotalInr;
    if (sub == 0) return 0;
    if (_appliedCoupon == 'GIVI10' || _appliedCoupon == 'VEYRA10') {
      return (sub * 0.10).round();
    }
    if (_appliedCoupon == 'FIRST150' && sub >= 799) return 150;
    if (_appliedCoupon == 'POTTERY15') return (sub * 0.15).round();
    return 0;
  }

  int get bagTotalInr =>
      (bagSubtotalInr - bagDiscountInr + giftWrapFeeInr).clamp(0, 9999999);

  int get bagTotalSavingsInr =>
      (bagMrpTotalInr - bagSubtotalInr).clamp(0, bagMrpTotalInr) + bagDiscountInr;
  List<VeyraNotification> get notifications => List.unmodifiable(_notifications);
  int get unreadNotificationsCount => _notifications.where((n) => n.unread).length;

  Creator get activeSellerCreator =>
      creatorById(_activeSellerCreatorId);
  bool get sellerPhoneVerified => _sellerPhoneVerified;
  int get sellerStorefrontViews => _sellerStorefrontViews;

  String tr(String key) => VeyraL10n.of(_language, key);

  Creator creatorById(String id) =>
      _creators.firstWhere((c) => c.id == id, orElse: () => _creators.first);

  List<VeyraProduct> productsByCreator(String creatorId) =>
      _products.where((p) => p.creatorId == creatorId).toList();

  List<ProductReview> reviewsForProduct(VeyraProduct product) {
    final added = _addedReviewsByProductId[product.id] ?? const [];
    return [...added, ...product.reviews];
  }

  List<ProductReview> reviewsForCreator(String creatorId) {
    final creatorProducts = productsByCreator(creatorId);
    return creatorProducts.expand(reviewsForProduct).toList();
  }

  void setTab(int index) {
    if (_currentTabIndex == index) return;
    _currentTabIndex = index;
    notifyListeners();
  }

  void toggleRole() {
    _role = _role == AppRole.customer ? AppRole.seller : AppRole.customer;
    notifyListeners();
    if (_authToken != null) {
      unawaited(_api.patchProfile(_authToken!, {'role': _role.name}));
    }
  }

  void setRole(AppRole nextRole) {
    if (_role == nextRole) return;
    _role = nextRole;
    notifyListeners();
    if (_authToken != null) {
      unawaited(_api.patchProfile(_authToken!, {'role': _role.name}));
    }
  }

  void toggleLanguage() {
    _language = _language == AppLanguage.en ? AppLanguage.hi : AppLanguage.en;
    notifyListeners();
    if (_authToken != null) {
      unawaited(_api.patchProfile(_authToken!, {'language': _language.code}));
    }
  }

  void setDraggingProduct(VeyraProduct? product) {
    if (_draggingProduct?.id == product?.id) return;
    _draggingProduct = product;
    notifyListeners();
  }

  void toggleGiftWrap([bool? enabled]) {
    _giftWrapSelected = enabled ?? !_giftWrapSelected;
    notifyListeners();
    _syncBagToBackend();
  }

  Future<void> refreshBackendHealth() async {
    final health = await _api.checkHealth();
    _backendHealth = health;
    notifyListeners();
  }

  Future<void> bootstrapBackendSession() async {
    await refreshBackendHealth();
    final savedToken = readStoredSessionToken();
    if (savedToken == null || savedToken.isEmpty) return;
    final bundle = await _api.fetchSessionMe(savedToken);
    if (bundle != null) {
      applySessionBundle(bundle);
    } else {
      saveStoredSessionToken(null);
    }
  }

  void applySessionBundle(AuthSessionBundle bundle) {
    _authToken = bundle.token.isNotEmpty ? bundle.token : _authToken;
    saveStoredSessionToken(_authToken);
    _isAuthenticated = true;
    _currentTabIndex = 0;

    final user = bundle.user;
    final email = (user['email'] as String?) ?? '';
    final name = (user['name'] as String?) ?? '';
    final phone = (user['phone'] as String?) ?? '';
    final upi = (user['upi'] as String?) ?? '';
    if (email.isNotEmpty) _userEmail = email;
    if (name.isNotEmpty) _userName = name;
    if (phone.isNotEmpty) _userPhone = phone;
    if (upi.isNotEmpty) _defaultUpi = upi;
    _isGmailLinked = user['gmailVerified'] == true;
    _userAvatarUrl = user['avatarUrl'] as String?;

    final roleStr = user['role'] as String?;
    if (roleStr == 'seller') {
      _role = AppRole.seller;
    } else if (roleStr == 'customer') {
      _role = AppRole.customer;
    }
    final sellerId = user['sellerCreatorId'] as String?;
    if (sellerId != null && sellerId.isNotEmpty) {
      _activeSellerCreatorId = sellerId;
    }

    if (user['darkMode'] is bool) _isDarkMode = user['darkMode'] as bool;
    if (user['language'] == 'HI' || user['language'] == 'हिं') {
      _language = AppLanguage.hi;
    } else if (user['language'] == 'EN') {
      _language = AppLanguage.en;
    }
    if (user['orderAlerts'] is bool) {
      _orderAlertsEnabled = user['orderAlerts'] as bool;
    }
    if (user['dropAlerts'] is bool) {
      _dropAlertsEnabled = user['dropAlerts'] as bool;
    }
    if (user['twoFactor'] is bool) {
      _twoFactorEnabled = user['twoFactor'] as bool;
    }
    if (user['codPreferred'] is bool) {
      _codPreferred = user['codPreferred'] as bool;
    }

    for (final c in bundle.creators.reversed) {
      if (!_creators.any((existing) => existing.id == c.id)) {
        _creators.insert(0, c);
      }
    }
    for (final addr in bundle.addresses.reversed) {
      if (!_savedAddresses.any((a) => a.id == addr.id)) {
        _savedAddresses.insert(0, addr);
      }
    }
    for (final ord in bundle.orders.reversed) {
      final idx = _customOrders.indexWhere((o) => o.id == ord.id);
      if (idx == -1) {
        _customOrders.insert(0, ord);
      } else {
        _customOrders[idx] = ord;
      }
    }
    if (bundle.bagItems.isNotEmpty) {
      _bagItems
        ..clear()
        ..addAll(bundle.bagItems);
      _appliedCoupon = bundle.coupon;
      _giftWrapSelected = bundle.giftWrap;
    }
    notifyListeners();
  }

  void _syncBagToBackend() {
    if (_authToken == null) return;
    unawaited(_api.syncBag(
      _authToken!,
      items: _bagItems,
      coupon: _appliedCoupon,
      giftWrap: _giftWrapSelected,
    ));
  }

  void loginWithAccount({
    required AppRole role,
    required String email,
    required String name,
    String? phone,
    bool gmailLinked = true,
    String? sellerCreatorId,
  }) {
    _isAuthenticated = true;
    _role = role;
    _currentTabIndex = 0;
    if (name.trim().isNotEmpty) _userName = name.trim();
    if (email.trim().isNotEmpty) {
      _userEmail = email.trim();
      final prefix = _userEmail.split('@').first.replaceAll(RegExp(r'[^a-zA-Z0-9._]'), '');
      if (prefix.isNotEmpty) {
        _defaultUpi = '$prefix@okicici';
      }
    }
    if (phone != null && phone.trim().isNotEmpty) _userPhone = phone.trim();
    _isGmailLinked = gmailLinked;
    if (role == AppRole.seller && sellerCreatorId != null) {
      _activeSellerCreatorId = sellerCreatorId;
    }
    notifyListeners();
    if (_api.enabled) {
      unawaited(_persistSessionFallback(role: role, sellerCreatorId: sellerCreatorId));
    }
  }

  Future<void> _persistSessionFallback({
    required AppRole role,
    String? sellerCreatorId,
  }) async {
    try {
      final bundle = await _api.createEmailSession(
        email: _userEmail.isEmpty ? 'guest.shopper@veyra.local' : _userEmail,
        name: _userName,
        role: role,
        phone: _userPhone,
        sellerCreatorId: sellerCreatorId,
      );
      _authToken = bundle.token;
      saveStoredSessionToken(bundle.token);
    } catch (_) {}
  }

  void linkGmail(String email, {String? name}) {
    if (email.trim().isEmpty) return;
    _userEmail = email.trim();
    _isGmailLinked = _userEmail.toLowerCase().endsWith('@gmail.com') ||
        _userEmail.contains('@');
    if (name != null && name.trim().isNotEmpty) {
      _userName = name.trim();
    }
    final prefix = _userEmail.split('@').first.replaceAll(RegExp(r'[^a-zA-Z0-9._]'), '');
    if (prefix.isNotEmpty) {
      _defaultUpi = '$prefix@okicici';
    }
    notifyListeners();
  }

  void updateUserProfile({String? name, String? phone, String? upi}) {
    if (name != null && name.trim().isNotEmpty) _userName = name.trim();
    if (phone != null && phone.trim().isNotEmpty) _userPhone = phone.trim();
    if (upi != null && upi.trim().isNotEmpty) _defaultUpi = upi.trim();
    notifyListeners();
    if (_authToken != null) {
      unawaited(_api.patchProfile(_authToken!, {
        if (name != null && name.trim().isNotEmpty) 'name': _userName,
        if (phone != null && phone.trim().isNotEmpty) 'phone': _userPhone,
        if (upi != null && upi.trim().isNotEmpty) 'upi': _defaultUpi,
      }));
    }
  }

  void signOut() {
    _isAuthenticated = false;
    _authToken = null;
    saveStoredSessionToken(null);
    _currentTabIndex = 0;
    _role = AppRole.customer;
    _isGmailLinked = false;
    _userAvatarUrl = null;
    notifyListeners();
  }

  void toggleOrderAlerts(bool v) {
    _orderAlertsEnabled = v;
    notifyListeners();
    if (_authToken != null) {
      unawaited(_api.patchProfile(_authToken!, {'orderAlerts': v}));
    }
  }

  void toggleDropAlerts(bool v) {
    _dropAlertsEnabled = v;
    notifyListeners();
    if (_authToken != null) {
      unawaited(_api.patchProfile(_authToken!, {'dropAlerts': v}));
    }
  }

  void toggleTwoFactor(bool v) {
    _twoFactorEnabled = v;
    notifyListeners();
    if (_authToken != null) {
      unawaited(_api.patchProfile(_authToken!, {'twoFactor': v}));
    }
  }

  void toggleCodPreferred(bool v) {
    _codPreferred = v;
    notifyListeners();
    if (_authToken != null) {
      unawaited(_api.patchProfile(_authToken!, {'codPreferred': v}));
    }
  }

  void removeAddress(String addressId) {
    _savedAddresses.removeWhere((a) => a.id == addressId);
    notifyListeners();
  }

  void toggleDarkMode([bool? enabled]) {
    _isDarkMode = enabled ?? !_isDarkMode;
    notifyListeners();
    if (_authToken != null) {
      unawaited(_api.patchProfile(_authToken!, {'darkMode': _isDarkMode}));
    }
  }

  void openExploreWithCategory(VeyraCategory? category, {String query = '', String? city}) {
    _exploreCategory = category;
    _exploreSearchQuery = query;
    _exploreCityFilter = city;
    _role = AppRole.customer;
    _currentTabIndex = 1;
    notifyListeners();
  }

  void setExploreCategory(VeyraCategory? category) {
    _exploreCategory = category;
    notifyListeners();
  }

  void setExploreQuery(String query) {
    _exploreSearchQuery = query;
    notifyListeners();
  }

  void setExploreCityFilter(String? city) {
    _exploreCityFilter = city;
    notifyListeners();
  }

  bool isWishlisted(String productId) => _wishlistIds.contains(productId);

  void toggleWishlist(String productId) {
    if (_wishlistIds.contains(productId)) {
      _wishlistIds.remove(productId);
    } else {
      _wishlistIds.add(productId);
    }
    notifyListeners();
  }

  bool isFollowing(String creatorId) => _followedCreatorIds.contains(creatorId);

  void toggleFollow(String creatorId) {
    if (_followedCreatorIds.contains(creatorId)) {
      _followedCreatorIds.remove(creatorId);
    } else {
      _followedCreatorIds.add(creatorId);
    }
    notifyListeners();
  }

  bool isCompared(String creatorId) => _compareCreatorIds.contains(creatorId);

  void toggleCompareCreator(String creatorId) {
    if (_compareCreatorIds.contains(creatorId)) {
      _compareCreatorIds.remove(creatorId);
    } else {
      if (_compareCreatorIds.length >= 3) {
        _compareCreatorIds.removeAt(0);
      }
      _compareCreatorIds.add(creatorId);
    }
    notifyListeners();
  }

  int followerCountFor(Creator creator) {
    final bonus = _followedCreatorIds.contains(creator.id) ? 1 : 0;
    return creator.followersCount + bonus;
  }

  List<VeyraProduct> get wishlistedProducts =>
      _products.where((p) => _wishlistIds.contains(p.id)).toList();

  List<Creator> get followedCreators =>
      _creators.where((c) => _followedCreatorIds.contains(c.id)).toList();

  List<Creator> get comparedCreators =>
      _creators.where((c) => _compareCreatorIds.contains(c.id)).toList();

  void addAddress(SavedAddress address) {
    _savedAddresses.insert(0, address);
    notifyListeners();
    if (_authToken != null) {
      unawaited(_api.saveAddress(_authToken!, address));
    }
  }

  void addToBag({
    required VeyraProduct product,
    required String selectedSize,
    required Color selectedColor,
    int quantity = 1,
    String customNote = '',
  }) {
    final safeQty = quantity.clamp(1, 5000);
    final idx = _bagItems.indexWhere((b) =>
        b.product.id == product.id &&
        b.selectedSize == selectedSize &&
        b.selectedColor.toARGB32() == selectedColor.toARGB32());
    if (idx != -1) {
      _bagItems[idx] = _bagItems[idx].copyWith(
        quantity: _bagItems[idx].quantity + safeQty,
      );
    } else {
      final creator = creatorById(product.creatorId);
      _bagItems.add(
        BagItem(
          id: 'bag_${DateTime.now().millisecondsSinceEpoch}_${_bagItems.length}',
          product: product,
          creatorName: creator.studioName,
          selectedSize: selectedSize,
          selectedColor: selectedColor,
          quantity: safeQty,
          customNote: customNote,
        ),
      );
    }
    notifyListeners();
    _syncBagToBackend();
  }

  void updateBagQuantity(String bagItemId, int delta) {
    final idx = _bagItems.indexWhere((b) => b.id == bagItemId);
    if (idx == -1) return;
    final nextQty = _bagItems[idx].quantity + delta;
    if (nextQty <= 0) {
      _bagItems.removeAt(idx);
    } else {
      _bagItems[idx] = _bagItems[idx].copyWith(quantity: nextQty);
    }
    notifyListeners();
    _syncBagToBackend();
  }

  bool applyCoupon(String code) {
    final normalized = code.trim().toUpperCase();
    if (normalized == 'GIVI10' ||
        normalized == 'VEYRA10' ||
        normalized == 'FIRST150' ||
        normalized == 'POTTERY15' ||
        normalized.isEmpty) {
      _appliedCoupon = normalized;
      notifyListeners();
      _syncBagToBackend();
      return true;
    }
    return false;
  }

  void checkoutBag({
    required String paymentMethod,
    required String deliveryAddress,
  }) {
    if (_bagItems.isEmpty) return;
    for (final item in _bagItems) {
      final creator = creatorById(item.product.creatorId);
      final total = item.lineTotalInr;
      final isEscrow = paymentMethod.contains('Escrow');
      final paidNow = isEscrow ? (total * 0.4).round() : total;
      final newOrder = CustomOrderRequest(
          id: 'ORD-${1000 + _customOrders.length * 41 + 17}',
          productTitle: item.quantity > 1
              ? '${item.product.title} ×${item.quantity}'
              : item.product.title,
          creatorId: creator.id,
          creatorName: creator.studioName,
          category: item.product.category,
          selectedColor: item.selectedColor,
          selectedSize: item.selectedSize,
          personalText: item.customNote,
          ideaDescription: 'Ordered via GIVI Bag ($paymentMethod)',
          specialInstructions: item.customNote,
          referenceLabels: [
            if (item.product.isFastShip48h) '48h Express',
            '14-Day Exchange Eligible',
          ],
          estimatedPriceInr: total,
          stage: OrderStage.advancePaid,
          createdAt: DateTime.now(),
          advancePaidInr: paidNow,
          paymentMethodLabel: paymentMethod,
          deliveryAddress: deliveryAddress,
          progressUpdates: [
            OrderProgressUpdate(
              id: 'pu_bag_${DateTime.now().millisecondsSinceEpoch}',
              stage: OrderStage.advancePaid,
              note: 'Order placed via Bag ($paymentMethod • ₹$paidNow paid).',
              timestampLabel: 'Just now',
            ),
          ],
      );
      _customOrders.insert(0, newOrder);
      if (_authToken != null) {
        unawaited(_api.saveOrder(_authToken!, newOrder));
      }
    }
    _bagItems.clear();
    _appliedCoupon = '';
    _giftWrapSelected = false;
    notifyListeners();
    _syncBagToBackend();
  }

  void submitCustomOrder(CustomOrderRequest request) {
    _customOrders.insert(0, request);
    _notifications.insert(
      0,
      VeyraNotification(
        id: 'n_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Request sent to ${request.creatorName}',
        body: 'Your customization brief (${request.id}) is awaiting their quote.',
        timeAgo: 'Just now',
        unread: true,
      ),
    );
    notifyListeners();
    if (_authToken != null) {
      unawaited(_api.saveOrder(_authToken!, request));
    }
  }

  CustomOrderRequest? orderById(String id) {
    final idx = _customOrders.indexWhere((o) => o.id == id);
    return idx == -1 ? null : _customOrders[idx];
  }

  void _replaceOrder(CustomOrderRequest updated) {
    final idx = _customOrders.indexWhere((o) => o.id == updated.id);
    if (idx != -1) {
      _customOrders[idx] = updated;
      notifyListeners();
      if (_authToken != null) {
        unawaited(_api.saveOrder(_authToken!, updated));
      }
    }
  }

  void sendMakerQuote({
    required String orderId,
    required int quotedPriceInr,
    required int deliveryDays,
    required String makerMessage,
  }) {
    final order = orderById(orderId);
    if (order == null) return;
    final advance = (quotedPriceInr * 0.4).round();
    final quote = OrderQuote(
      quotedPriceInr: quotedPriceInr,
      advanceAmountInr: advance,
      deliveryDays: deliveryDays,
      makerMessage: makerMessage,
      createdAt: DateTime.now(),
    );
    final updatedMessages = [
      ...order.messages,
      ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        senderRole: AppRole.seller,
        senderName: order.creatorName,
        body: 'Sent custom quote: ₹$quotedPriceInr (Est. $deliveryDays days). $makerMessage',
        timestampLabel: 'Just now',
        proposedPriceInr: quotedPriceInr,
      ),
    ];
    final updatedProgress = [
      ...order.progressUpdates,
      OrderProgressUpdate(
        id: 'pu_${DateTime.now().millisecondsSinceEpoch}',
        stage: OrderStage.quoted,
        note: 'Quote received for ₹$quotedPriceInr (40% Escrow advance: ₹$advance).',
        timestampLabel: 'Just now',
      ),
    ];
    _replaceOrder(
      order.copyWith(
        stage: OrderStage.quoted,
        estimatedPriceInr: quotedPriceInr,
        quote: quote,
        messages: updatedMessages,
        progressUpdates: updatedProgress,
      ),
    );
  }

  void sendChatMessage({
    required String orderId,
    required AppRole senderRole,
    required String body,
    int? proposedPriceInr,
  }) {
    final order = orderById(orderId);
    if (order == null || body.trim().isEmpty) return;
    final senderName = senderRole == AppRole.customer ? _userName : order.creatorName;
    final msg = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      senderRole: senderRole,
      senderName: senderName,
      body: body.trim(),
      timestampLabel: 'Just now',
      proposedPriceInr: proposedPriceInr,
    );
    _replaceOrder(order.copyWith(messages: [...order.messages, msg]));
  }

  void bookVideoConsultation(String orderId, String slotLabel) {
    final order = orderById(orderId);
    if (order == null) return;
    final msg = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      senderRole: AppRole.customer,
      senderName: _userName,
      body: 'Booked a 15-min design video call ($slotLabel) via GIVI Meet.',
      timestampLabel: 'Just now',
    );
    _replaceOrder(
      order.copyWith(
        videoCallBooked: true,
        messages: [...order.messages, msg],
      ),
    );
  }

  void payAdvanceEscrow({
    required String orderId,
    required int advanceAmountInr,
    required String paymentMethodLabel,
    required String deliveryAddress,
  }) {
    final order = orderById(orderId);
    if (order == null) return;
    final update = OrderProgressUpdate(
      id: 'pu_${DateTime.now().millisecondsSinceEpoch}',
      stage: OrderStage.advancePaid,
      note:
          '₹$advanceAmountInr paid via $paymentMethodLabel • Held safely in GIVI Escrow until delivery.',
      timestampLabel: 'Just now',
    );
    _replaceOrder(
      order.copyWith(
        stage: OrderStage.advancePaid,
        advancePaidInr: advanceAmountInr,
        paymentMethodLabel: paymentMethodLabel,
        deliveryAddress: deliveryAddress,
        progressUpdates: [...order.progressUpdates, update],
      ),
    );
  }

  void postOrderProgress({
    required String orderId,
    required OrderStage nextStage,
    required String note,
    String? photoAsset,
    String? trackingCode,
  }) {
    final order = orderById(orderId);
    if (order == null) return;
    final update = OrderProgressUpdate(
      id: 'pu_${DateTime.now().millisecondsSinceEpoch}',
      stage: nextStage,
      note: note,
      timestampLabel: 'Just now',
      photoAsset: photoAsset,
    );
    _replaceOrder(
      order.copyWith(
        stage: nextStage,
        trackingCode: trackingCode ?? order.trackingCode,
        advancePaidInr: nextStage == OrderStage.delivered
            ? order.finalTotalInr
            : order.advancePaidInr,
        progressUpdates: [...order.progressUpdates, update],
      ),
    );
  }

  void raiseDispute({
    required String orderId,
    required String reason,
    required String details,
  }) {
    final order = orderById(orderId);
    if (order == null) return;
    _replaceOrder(
      order.copyWith(
        dispute: DisputeTicket(
          id: 'DSP-${DateTime.now().millisecondsSinceEpoch % 10000}',
          reason: reason,
          details: details,
          status: 'Platform Mediation Active • Escrow Protected',
          createdAtLabel: 'Just now',
        ),
      ),
    );
  }

  void submitVerifiedReview({
    required String orderId,
    required double rating,
    required String comment,
    String? photoAsset,
  }) {
    final order = orderById(orderId);
    if (order == null || order.stage != OrderStage.delivered) return;
    final targetProduct = _products.firstWhere(
      (p) => p.creatorId == order.creatorId,
      orElse: () => _products.first,
    );
    final handleSlug = _userName
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '');
    final review = ProductReview(
      id: 'rev_${DateTime.now().millisecondsSinceEpoch}',
      authorName: '$_userName · Verified',
      authorHandle: '@${handleSlug.isEmpty ? 'member' : handleSlug}',
      rating: rating,
      comment: '"${comment.trim()}"',
      dateLabel: 'Verified Purchase • Just now',
      customNote: 'Custom: ${order.selectedSize}',
      isVerifiedPurchase: true,
      photoAsset: photoAsset,
    );
    _addedReviewsByProductId.putIfAbsent(targetProduct.id, () => []).insert(0, review);
    _replaceOrder(order.copyWith(reviewed: true));
  }

  // --- Seller Portal Actions (Auto Page Builder, Add Product, Verification) ---

  void setActiveSellerCreator(String creatorId) {
    _activeSellerCreatorId = creatorId;
    notifyListeners();
  }

  void verifySellerPhone() {
    _sellerPhoneVerified = true;
    notifyListeners();
  }

  Creator registerAutoGeneratedMakerPage({
    required String ownerName,
    required String studioName,
    required String craftType,
    required String city,
    required String instagramHandle,
    required String tagline,
    required String story,
    required VeyraCategory primaryCategory,
    required int priceFromInr,
    required int minDays,
    required int maxDays,
    required int monthlyCapacity,
    String? documentaryTitle,
    FoodComplianceInfo? foodCompliance,
  }) {
    final id = 'c_custom_${DateTime.now().millisecondsSinceEpoch}';
    final slug = studioName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    final newCreator = Creator(
      id: id,
      slug: slug,
      name: ownerName,
      studioName: studioName,
      craftType: craftType,
      tagline: tagline.isEmpty ? craftType : tagline,
      bio: story,
      location: city,
      teamSummary: 'Independent studio',
      instagramHandle: instagramHandle,
      avatarAsset: primaryCategory.previewAsset,
      coverAsset: primaryCategory.previewAsset,
      specialties: [primaryCategory],
      rating: 5.0,
      reviewCount: 1,
      followersCount: 120,
      completedOrders: 0,
      priceFromInr: priceFromInr,
      minDeliveryDays: minDays,
      maxDeliveryDays: maxDays,
      monthlyCapacity: monthlyCapacity,
      acceptsCustomOrders: true,
      customTurnaround: '$minDays–$maxDays days',
      isFeatured: true,
      verificationLevel: VerificationLevel.basic,
      foodCompliance: foodCompliance,
      documentary: documentaryTitle != null && documentaryTitle.trim().isNotEmpty
          ? MakerDocumentary(
              title: documentaryTitle.trim(),
              durationLabel: '3 min',
              videoSummary: story,
              thumbnailAsset: primaryCategory.previewAsset,
              steps: const [
                MakingStep(
                  stepNumber: 1,
                  title: 'Design & Shade Selection',
                  detail: 'Confirm colour, size, and reference photo with customer.',
                  durationNote: 'Day 1',
                ),
                MakingStep(
                  stepNumber: 2,
                  title: 'Handmade Crafting',
                  detail: 'Crafted to order with progress photos.',
                  durationNote: 'Day 2–6',
                ),
              ],
            )
          : null,
    );
    _creators.insert(0, newCreator);
    _activeSellerCreatorId = id;
    _sellerStorefrontViews += 1;
    notifyListeners();
    if (_authToken != null) {
      unawaited(_api.saveCreator(_authToken!, newCreator));
    }
    return newCreator;
  }

  void addSellerProduct({
    required String title,
    required String subtitle,
    required int basePriceInr,
    required VeyraCategory category,
    required String deliveryDays,
    required List<CustomizationOption> options,
  }) {
    final seller = activeSellerCreator;
    final newProduct = VeyraProduct(
      id: 'p_seller_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      subtitle: subtitle,
      description: '$subtitle Handcrafted to order by ${seller.studioName} in ${seller.cityShort}.',
      craftStory: 'Made to order in ${seller.location} with step-by-step progress photos.',
      priceInr: basePriceInr,
      category: category,
      creatorId: seller.id,
      imageAssets: [category.previewAsset],
      rating: 5.0,
      reviewCount: 0,
      deliveryDays: deliveryDays,
      isExpress: false,
      isTrending: false,
      isNewArrival: true,
      isForYou: true,
      badgeText: 'CUSTOMIZABLE',
      availableColors: const [
        Color(0xFFCBB6F8),
        Color(0xFFF6D2E1),
        Color(0xFFF3E4CE),
      ],
      availableSizes: const ['Standard Custom', 'Made to Measure'],
      customPrompts: options.map((o) => '${o.label} (+₹${o.extraPriceInr})').toList(),
      customizationOptions: options,
      reviews: const [],
    );
    _products.insert(0, newProduct);
    notifyListeners();
  }

  void upgradeSellerVerification(VerificationLevel nextLevel) {
    final idx = _creators.indexWhere((c) => c.id == _activeSellerCreatorId);
    if (idx == -1) return;
    final old = _creators[idx];
    _creators[idx] = Creator(
      id: old.id,
      slug: old.slug,
      name: old.name,
      studioName: old.studioName,
      craftType: old.craftType,
      tagline: old.tagline,
      bio: old.bio,
      location: old.location,
      teamSummary: old.teamSummary,
      instagramHandle: old.instagramHandle,
      avatarAsset: old.avatarAsset,
      coverAsset: old.coverAsset,
      specialties: old.specialties,
      rating: old.rating,
      reviewCount: old.reviewCount,
      followersCount: old.followersCount,
      completedOrders: old.completedOrders,
      priceFromInr: old.priceFromInr,
      minDeliveryDays: old.minDeliveryDays,
      maxDeliveryDays: old.maxDeliveryDays,
      monthlyCapacity: old.monthlyCapacity,
      acceptsCustomOrders: old.acceptsCustomOrders,
      customTurnaround: old.customTurnaround,
      isFeatured: old.isFeatured,
      verificationLevel: nextLevel,
      documentary: old.documentary,
      supportsBulkOrders: old.supportsBulkOrders,
      supportsSwatchSample: old.supportsSwatchSample,
      supportsVideoConsult: old.supportsVideoConsult,
      mapX: old.mapX,
      mapY: old.mapY,
      foundedYear: old.foundedYear,
      materialsSummary: old.materialsSummary,
      signaturePromise: old.signaturePromise,
      foodCompliance: old.foodCompliance,
    );
    notifyListeners();
  }

  // Seller analytics helpers
  int get sellerPendingRequestsCount => _customOrders
      .where((o) =>
          o.creatorId == _activeSellerCreatorId && o.stage == OrderStage.requested)
      .length;

  int get sellerEscrowHeldInr => _customOrders
      .where((o) =>
          o.creatorId == _activeSellerCreatorId &&
          o.stage != OrderStage.delivered &&
          o.advancePaidInr > 0)
      .fold(0, (sum, o) => sum + o.advancePaidInr);

  int get sellerTotalEarningsInr => _customOrders
      .where((o) =>
          o.creatorId == _activeSellerCreatorId && o.stage == OrderStage.delivered)
      .fold(0, (sum, o) => sum + o.finalTotalInr);
}

class VeyraScope extends InheritedNotifier<VeyraAppState> {
  const VeyraScope({
    super.key,
    required VeyraAppState state,
    required super.child,
  }) : super(notifier: state);

  static VeyraAppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<VeyraScope>();
    assert(scope != null, 'VeyraScope not found in widget tree');
    return scope!.notifier!;
  }
}
