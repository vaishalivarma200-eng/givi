import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import '../data/veyra_data.dart';
import '../models/veyra_models.dart';

class VeyraApiException implements Exception {
  VeyraApiException(this.message, [this.statusCode]);

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class BackendHealth {
  const BackendHealth({
    required this.ok,
    required this.googleOAuthConfigured,
    this.googleClientId,
    required this.gmailSmtpConfigured,
    this.gmailSender,
  });

  final bool ok;
  final bool googleOAuthConfigured;
  final String? googleClientId;
  final bool gmailSmtpConfigured;
  final String? gmailSender;
}

class OtpRequestResult {
  const OtpRequestResult({
    required this.deliveryMode,
    required this.message,
    this.devOtp,
    required this.smtpConfigured,
  });

  final String deliveryMode;
  final String message;
  final String? devOtp;
  final bool smtpConfigured;
}

class AuthSessionBundle {
  const AuthSessionBundle({
    required this.token,
    required this.user,
    required this.addresses,
    required this.orders,
    required this.creators,
    required this.bagItems,
    required this.coupon,
    required this.giftWrap,
  });

  final String token;
  final Map<String, dynamic> user;
  final List<SavedAddress> addresses;
  final List<CustomOrderRequest> orders;
  final List<Creator> creators;
  final List<BagItem> bagItems;
  final String coupon;
  final bool giftWrap;
}

class VeyraApiClient {
  VeyraApiClient({
    this.baseUrl = 'http://127.0.0.1:8787',
    http.Client? client,
    this.enabled = true,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;
  final bool enabled;

  Map<String, String> _headers([String? token]) => {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  Future<Map<String, dynamic>> _decodeResponse(http.Response res) async {
    final text = res.body.trim();
    final Map<String, dynamic> json =
        text.isEmpty ? {} : jsonDecode(text) as Map<String, dynamic>;
    if (res.statusCode >= 400) {
      throw VeyraApiException(
        (json['error'] as String?) ?? 'Request failed (${res.statusCode})',
        res.statusCode,
      );
    }
    return json;
  }

  Future<BackendHealth?> checkHealth() async {
    if (!enabled) return null;
    try {
      final res = await _client
          .get(Uri.parse('$baseUrl/api/health'))
          .timeout(const Duration(seconds: 2));
      final data = await _decodeResponse(res);
      return BackendHealth(
        ok: data['ok'] == true,
        googleOAuthConfigured: data['googleOAuthConfigured'] == true,
        googleClientId: data['googleClientId'] as String?,
        gmailSmtpConfigured: data['gmailSmtpConfigured'] == true,
        gmailSender: data['gmailSender'] as String?,
      );
    } catch (_) {
      return null;
    }
  }

  Future<String> saveGoogleClientId(String clientId) async {
    final res = await _client
        .post(
          Uri.parse('$baseUrl/api/config/google-client-id'),
          headers: _headers(),
          body: jsonEncode({'clientId': clientId.trim()}),
        )
        .timeout(const Duration(seconds: 4));
    final data = await _decodeResponse(res);
    return (data['googleClientId'] as String?) ?? clientId.trim();
  }

  Future<AuthSessionBundle> signInWithGoogleToken({
    String? idToken,
    String? accessToken,
    required AppRole role,
    String? phone,
    String? sellerCreatorId,
    Creator? newCreator,
  }) async {
    final res = await _client
        .post(
          Uri.parse('$baseUrl/api/auth/google'),
          headers: _headers(),
          body: jsonEncode({
            'idToken': ?idToken,
            'accessToken': ?accessToken,
            'role': role.name,
            'phone': ?phone,
            'sellerCreatorId': ?sellerCreatorId,
            if (newCreator != null) 'creatorPayload': creatorToJson(newCreator),
          }),
        )
        .timeout(const Duration(seconds: 10));
    final data = await _decodeResponse(res);
    return _parseSessionBundle(data);
  }

  Future<OtpRequestResult> requestGmailOtp({
    required String email,
    String? name,
  }) async {
    final res = await _client
        .post(
          Uri.parse('$baseUrl/api/auth/otp/request'),
          headers: _headers(),
          body: jsonEncode({
            'email': email.trim(),
            if (name != null) 'name': name.trim(),
          }),
        )
        .timeout(const Duration(seconds: 14));
    final data = await _decodeResponse(res);
    return OtpRequestResult(
      deliveryMode: (data['deliveryMode'] as String?) ?? 'local_sandbox',
      message: (data['message'] as String?) ?? 'Verification code generated.',
      devOtp: data['devOtp'] as String?,
      smtpConfigured: data['smtpConfigured'] != false,
    );
  }

  Future<AuthSessionBundle> verifyGmailOtp({
    required String email,
    required String code,
    required AppRole role,
    required String name,
    String? phone,
    String? sellerCreatorId,
    Creator? newCreator,
  }) async {
    final res = await _client
        .post(
          Uri.parse('$baseUrl/api/auth/otp/verify'),
          headers: _headers(),
          body: jsonEncode({
            'email': email.trim(),
            'code': code.trim(),
            'role': role.name,
            'name': name.trim(),
            if (phone != null) 'phone': phone.trim(),
            'sellerCreatorId': ?sellerCreatorId,
            if (newCreator != null) 'creatorPayload': creatorToJson(newCreator),
          }),
        )
        .timeout(const Duration(seconds: 6));
    final data = await _decodeResponse(res);
    return _parseSessionBundle(data);
  }

  Future<AuthSessionBundle> createEmailSession({
    required String email,
    required String name,
    required AppRole role,
    String? phone,
    String? sellerCreatorId,
    Creator? newCreator,
  }) async {
    final res = await _client
        .post(
          Uri.parse('$baseUrl/api/auth/session'),
          headers: _headers(),
          body: jsonEncode({
            'email': email.trim(),
            'name': name.trim(),
            'role': role.name,
            if (phone != null) 'phone': phone.trim(),
            'sellerCreatorId': ?sellerCreatorId,
            if (newCreator != null) 'creatorPayload': creatorToJson(newCreator),
          }),
        )
        .timeout(const Duration(seconds: 5));
    final data = await _decodeResponse(res);
    return _parseSessionBundle(data);
  }

  Future<AuthSessionBundle?> fetchSessionMe(String token) async {
    if (!enabled || token.isEmpty) return null;
    try {
      final res = await _client
          .get(Uri.parse('$baseUrl/api/auth/me'), headers: _headers(token))
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 401) return null;
      final data = await _decodeResponse(res);
      return _parseSessionBundle({...data, 'token': token});
    } catch (_) {
      return null;
    }
  }

  Future<void> patchProfile(String token, Map<String, dynamic> patch) async {
    if (!enabled || token.isEmpty) return;
    try {
      await _client
          .patch(
            Uri.parse('$baseUrl/api/profile'),
            headers: _headers(token),
            body: jsonEncode(patch),
          )
          .timeout(const Duration(seconds: 4));
    } catch (_) {}
  }

  Future<void> saveAddress(String token, SavedAddress address) async {
    if (!enabled || token.isEmpty) return;
    try {
      await _client
          .post(
            Uri.parse('$baseUrl/api/addresses'),
            headers: _headers(token),
            body: jsonEncode(addressToJson(address)),
          )
          .timeout(const Duration(seconds: 4));
    } catch (_) {}
  }

  Future<void> saveCreator(String token, Creator creator) async {
    if (!enabled || token.isEmpty) return;
    try {
      await _client
          .post(
            Uri.parse('$baseUrl/api/creators'),
            headers: _headers(token),
            body: jsonEncode(creatorToJson(creator)),
          )
          .timeout(const Duration(seconds: 4));
    } catch (_) {}
  }

  Future<void> saveOrder(String token, CustomOrderRequest order) async {
    if (!enabled || token.isEmpty) return;
    try {
      await _client
          .post(
            Uri.parse('$baseUrl/api/orders'),
            headers: _headers(token),
            body: jsonEncode(orderToJson(order)),
          )
          .timeout(const Duration(seconds: 4));
    } catch (_) {}
  }

  Future<void> syncBag(
    String token, {
    required List<BagItem> items,
    required String coupon,
    required bool giftWrap,
  }) async {
    if (!enabled || token.isEmpty) return;
    try {
      await _client
          .put(
            Uri.parse('$baseUrl/api/bag'),
            headers: _headers(token),
            body: jsonEncode({
              'items': items.map(bagItemToJson).toList(),
              'coupon': coupon,
              'giftWrap': giftWrap,
            }),
          )
          .timeout(const Duration(seconds: 4));
    } catch (_) {}
  }

  AuthSessionBundle _parseSessionBundle(Map<String, dynamic> data) {
    final rawAddresses = (data['addresses'] as List<dynamic>? ?? const []);
    final rawOrders = (data['orders'] as List<dynamic>? ?? const []);
    final rawCreators = (data['creators'] as List<dynamic>? ?? const []);
    final bagMap = (data['bag'] as Map<String, dynamic>?) ?? const {};
    final rawBagItems = (bagMap['items'] as List<dynamic>? ?? const []);

    return AuthSessionBundle(
      token: (data['token'] as String?) ?? '',
      user: (data['user'] as Map<String, dynamic>?) ?? const {},
      addresses: rawAddresses
          .map((e) => addressFromJson(e as Map<String, dynamic>))
          .toList(),
      orders: rawOrders
          .map((e) => orderFromJson(e as Map<String, dynamic>))
          .toList(),
      creators: rawCreators
          .map((e) => creatorFromJson(e as Map<String, dynamic>))
          .toList(),
      bagItems: rawBagItems
          .map((e) => bagItemFromJson(e as Map<String, dynamic>))
          .whereType<BagItem>()
          .toList(),
      coupon: (bagMap['coupon'] as String?) ?? '',
      giftWrap: bagMap['giftWrap'] == true,
    );
  }

  static Map<String, dynamic> addressToJson(SavedAddress a) => {
        'id': a.id,
        'label': a.label,
        'recipientName': a.recipientName,
        'phone': a.phone,
        'addressLine': a.addressLine,
        'cityPin': a.cityPin,
      };

  static SavedAddress addressFromJson(Map<String, dynamic> m) => SavedAddress(
        id: (m['id'] as String?) ?? '',
        label: (m['label'] as String?) ?? 'Home',
        recipientName: (m['recipientName'] as String?) ?? '',
        phone: (m['phone'] as String?) ?? '',
        addressLine: (m['addressLine'] as String?) ?? '',
        cityPin: (m['cityPin'] as String?) ?? '',
      );

  static Map<String, dynamic> bagItemToJson(BagItem b) => {
        'id': b.id,
        'productId': b.product.id,
        'creatorName': b.creatorName,
        'selectedSize': b.selectedSize,
        'colorValue': b.selectedColor.toARGB32(),
        'quantity': b.quantity,
        'customNote': b.customNote,
      };

  static BagItem? bagItemFromJson(Map<String, dynamic> m) {
    final prodId = m['productId'] as String?;
    if (prodId == null) return null;
    final prod = VeyraData.products.firstWhere(
      (p) => p.id == prodId,
      orElse: () => VeyraData.products.first,
    );
    return BagItem(
      id: (m['id'] as String?) ?? '${prod.id}_${m['selectedSize']}',
      product: prod,
      creatorName: (m['creatorName'] as String?) ?? '',
      selectedSize: (m['selectedSize'] as String?) ?? prod.availableSizes.first,
      selectedColor: Color((m['colorValue'] as int?) ?? prod.availableColors.first.toARGB32()),
      quantity: (m['quantity'] as int?) ?? 1,
      customNote: (m['customNote'] as String?) ?? '',
    );
  }

  static Map<String, dynamic> creatorToJson(Creator c) => {
        'id': c.id,
        'slug': c.slug,
        'name': c.name,
        'studioName': c.studioName,
        'craftType': c.craftType,
        'tagline': c.tagline,
        'bio': c.bio,
        'location': c.location,
        'teamSummary': c.teamSummary,
        'instagramHandle': c.instagramHandle,
        'avatarAsset': c.avatarAsset,
        'coverAsset': c.coverAsset,
        'specialties': c.specialties.map((s) => s.name).toList(),
        'priceFromInr': c.priceFromInr,
        'minDeliveryDays': c.minDeliveryDays,
        'maxDeliveryDays': c.maxDeliveryDays,
        'monthlyCapacity': c.monthlyCapacity,
        'customTurnaround': c.customTurnaround,
        'verificationLevel': c.verificationLevel.name,
        if (c.foodCompliance != null)
          'foodCompliance': {
            'fssaiLicenseNumber': c.foodCompliance!.fssaiLicenseNumber,
            'fssaiLicenseType': c.foodCompliance!.fssaiLicenseType,
            'ingredients': c.foodCompliance!.ingredients,
            'allergenInfo': c.foodCompliance!.allergenInfo,
            'shelfLife': c.foodCompliance!.shelfLife,
            'storageDetails': c.foodCompliance!.storageDetails,
            'isVeg': c.foodCompliance!.isVeg,
          },
      };

  static Creator creatorFromJson(Map<String, dynamic> m) {
    final specNames = (m['specialties'] as List<dynamic>? ?? const ['sarees']);
    final specs = specNames
        .map((n) => VeyraCategory.values.firstWhere(
              (c) => c.name == n,
              orElse: () => VeyraCategory.sarees,
            ))
        .toList();
    final fc = m['foodCompliance'] as Map<String, dynamic>?;
    return Creator(
      id: (m['id'] as String?) ?? '',
      slug: (m['slug'] as String?) ?? '',
      name: (m['name'] as String?) ?? '',
      studioName: (m['studioName'] as String?) ?? '',
      craftType: (m['craftType'] as String?) ?? '',
      tagline: (m['tagline'] as String?) ?? '',
      bio: (m['bio'] as String?) ?? '',
      location: (m['location'] as String?) ?? '',
      teamSummary: (m['teamSummary'] as String?) ?? 'Independent studio',
      instagramHandle: (m['instagramHandle'] as String?) ?? '',
      avatarAsset: (m['avatarAsset'] as String?) ?? specs.first.previewAsset,
      coverAsset: (m['coverAsset'] as String?) ?? specs.first.previewAsset,
      specialties: specs,
      rating: 5.0,
      reviewCount: 1,
      followersCount: 120,
      completedOrders: 0,
      priceFromInr: (m['priceFromInr'] as int?) ?? 799,
      minDeliveryDays: (m['minDeliveryDays'] as int?) ?? 5,
      maxDeliveryDays: (m['maxDeliveryDays'] as int?) ?? 8,
      monthlyCapacity: (m['monthlyCapacity'] as int?) ?? 50,
      acceptsCustomOrders: true,
      customTurnaround: (m['customTurnaround'] as String?) ?? '5–8 days',
      isFeatured: true,
      verificationLevel: VerificationLevel.values.firstWhere(
        (v) => v.name == m['verificationLevel'],
        orElse: () => VerificationLevel.basic,
      ),
      foodCompliance: fc == null
          ? null
          : FoodComplianceInfo(
              fssaiLicenseNumber: (fc['fssaiLicenseNumber'] as String?) ?? '',
              fssaiLicenseType: (fc['fssaiLicenseType'] as String?) ?? '',
              ingredients: (fc['ingredients'] as String?) ?? '',
              allergenInfo: (fc['allergenInfo'] as String?) ?? '',
              shelfLife: (fc['shelfLife'] as String?) ?? '',
              storageDetails: (fc['storageDetails'] as String?) ?? '',
              isVeg: fc['isVeg'] != false,
            ),
    );
  }

  static Map<String, dynamic> orderToJson(CustomOrderRequest o) => {
        'id': o.id,
        'productTitle': o.productTitle,
        'creatorId': o.creatorId,
        'creatorName': o.creatorName,
        'category': o.category.name,
        'selectedColor': o.selectedColor.toARGB32(),
        'selectedSize': o.selectedSize,
        'personalText': o.personalText,
        'ideaDescription': o.ideaDescription,
        'specialInstructions': o.specialInstructions,
        'referenceLabels': o.referenceLabels,
        'estimatedPriceInr': o.estimatedPriceInr,
        'stage': o.stage.name,
        'createdAt': o.createdAt.toIso8601String(),
        'selectedAddOns': o.selectedAddOns,
        'budgetInr': o.budgetInr,
        'deadlineLabel': o.deadlineLabel,
        'isBulkOrder': o.isBulkOrder,
        'bulkQuantity': o.bulkQuantity,
        'requestSwatchFirst': o.requestSwatchFirst,
        'isGiftMode': o.isGiftMode,
        'giftReceiverAddress': o.giftReceiverAddress,
        'giftMessage': o.giftMessage,
        'advancePaidInr': o.advancePaidInr,
        'paymentMethodLabel': o.paymentMethodLabel,
        'deliveryAddress': o.deliveryAddress,
        'trackingCode': o.trackingCode,
        'reviewed': o.reviewed,
        'videoCallBooked': o.videoCallBooked,
        if (o.quote != null)
          'quote': {
            'quotedPriceInr': o.quote!.quotedPriceInr,
            'advanceAmountInr': o.quote!.advanceAmountInr,
            'deliveryDays': o.quote!.deliveryDays,
            'makerMessage': o.quote!.makerMessage,
            'createdAt': o.quote!.createdAt.toIso8601String(),
          },
        'messages': o.messages
            .map((m) => {
                  'id': m.id,
                  'senderRole': m.senderRole.name,
                  'senderName': m.senderName,
                  'body': m.body,
                  'timestampLabel': m.timestampLabel,
                  'proposedPriceInr': m.proposedPriceInr,
                })
            .toList(),
        'progressUpdates': o.progressUpdates
            .map((p) => {
                  'id': p.id,
                  'stage': p.stage.name,
                  'note': p.note,
                  'timestampLabel': p.timestampLabel,
                  'photoAsset': p.photoAsset,
                })
            .toList(),
      };

  static CustomOrderRequest orderFromJson(Map<String, dynamic> m) {
    final q = m['quote'] as Map<String, dynamic>?;
    return CustomOrderRequest(
      id: (m['id'] as String?) ?? '',
      productTitle: (m['productTitle'] as String?) ?? '',
      creatorId: (m['creatorId'] as String?) ?? 'c1',
      creatorName: (m['creatorName'] as String?) ?? '',
      category: VeyraCategory.values.firstWhere(
        (c) => c.name == m['category'],
        orElse: () => VeyraCategory.sarees,
      ),
      selectedColor: Color((m['selectedColor'] as int?) ?? 0xFFCBB6F8),
      selectedSize: (m['selectedSize'] as String?) ?? 'Standard',
      personalText: (m['personalText'] as String?) ?? '',
      ideaDescription: (m['ideaDescription'] as String?) ?? '',
      specialInstructions: (m['specialInstructions'] as String?) ?? '',
      referenceLabels:
          (m['referenceLabels'] as List<dynamic>? ?? const []).cast<String>(),
      estimatedPriceInr: (m['estimatedPriceInr'] as int?) ?? 0,
      stage: OrderStage.values.firstWhere(
        (s) => s.name == m['stage'],
        orElse: () => OrderStage.requested,
      ),
      createdAt: DateTime.tryParse((m['createdAt'] as String?) ?? '') ??
          DateTime.now(),
      selectedAddOns:
          (m['selectedAddOns'] as List<dynamic>? ?? const []).cast<String>(),
      budgetInr: m['budgetInr'] as int?,
      deadlineLabel: m['deadlineLabel'] as String?,
      isBulkOrder: m['isBulkOrder'] == true,
      bulkQuantity: (m['bulkQuantity'] as int?) ?? 1,
      requestSwatchFirst: m['requestSwatchFirst'] == true,
      isGiftMode: m['isGiftMode'] == true,
      giftReceiverAddress: m['giftReceiverAddress'] as String?,
      giftMessage: m['giftMessage'] as String?,
      advancePaidInr: (m['advancePaidInr'] as int?) ?? 0,
      paymentMethodLabel: m['paymentMethodLabel'] as String?,
      deliveryAddress: m['deliveryAddress'] as String?,
      trackingCode: m['trackingCode'] as String?,
      reviewed: m['reviewed'] == true,
      videoCallBooked: m['videoCallBooked'] == true,
      quote: q == null
          ? null
          : OrderQuote(
              quotedPriceInr: (q['quotedPriceInr'] as int?) ?? 0,
              advanceAmountInr: (q['advanceAmountInr'] as int?) ?? 0,
              deliveryDays: (q['deliveryDays'] as int?) ?? 7,
              makerMessage: (q['makerMessage'] as String?) ?? '',
              createdAt:
                  DateTime.tryParse((q['createdAt'] as String?) ?? '') ??
                      DateTime.now(),
            ),
      messages: (m['messages'] as List<dynamic>? ?? const []).map((raw) {
        final cm = raw as Map<String, dynamic>;
        return ChatMessage(
          id: (cm['id'] as String?) ?? '',
          senderRole: AppRole.values.firstWhere(
            (r) => r.name == cm['senderRole'],
            orElse: () => AppRole.customer,
          ),
          senderName: (cm['senderName'] as String?) ?? '',
          body: (cm['body'] as String?) ?? '',
          timestampLabel: (cm['timestampLabel'] as String?) ?? 'Now',
          proposedPriceInr: cm['proposedPriceInr'] as int?,
        );
      }).toList(),
      progressUpdates:
          (m['progressUpdates'] as List<dynamic>? ?? const []).map((raw) {
        final pu = raw as Map<String, dynamic>;
        return OrderProgressUpdate(
          id: (pu['id'] as String?) ?? '',
          stage: OrderStage.values.firstWhere(
            (s) => s.name == pu['stage'],
            orElse: () => OrderStage.inMaking,
          ),
          note: (pu['note'] as String?) ?? '',
          timestampLabel: (pu['timestampLabel'] as String?) ?? 'Now',
          photoAsset: pu['photoAsset'] as String?,
        );
      }).toList(),
    );
  }
}
