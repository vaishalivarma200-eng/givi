import 'package:material_ui/material_ui.dart';

enum AppRole { customer, seller }

enum AppLanguage {
  en('EN', 'English'),
  hi('हिं', 'हिन्दी');

  const AppLanguage(this.code, this.label);
  final String code;
  final String label;
}

enum VerificationLevel {
  basic('Basic Verified', 'Phone & Instagram verified'),
  verified('Verified Maker', 'ID & business proof verified'),
  trusted('Trusted Maker', 'Documentary + 10+ orders + 4.0★+');

  const VerificationLevel(this.label, this.description);
  final String label;
  final String description;
}

enum OrderStage {
  requested('Requested', 'Waiting for maker quote'),
  quoted('Quoted', 'Maker sent quote • Review & pay advance'),
  advancePaid('Advance Paid', 'Held safely in GIVI Escrow'),
  inMaking('In Making', 'Maker is crafting your piece'),
  shipped('Shipped', 'On the way to you'),
  delivered('Delivered', 'Delivered • Verified review unlocked');

  const OrderStage(this.label, this.subtitle);
  final String label;
  final String subtitle;
}

enum VeyraCategory {
  jewelry(
    'Jewellery',
    'Jewellery & Charms',
    Icons.diamond_outlined,
    'Initials, charms and long stories.',
    'assets/images/pearl_jewelry.jpg',
  ),
  sarees(
    'Clothing & sarees',
    'Handloom & Sarees',
    Icons.checkroom_outlined,
    'Woven, painted, embroidered, made to keep.',
    'assets/images/custom_saree.jpg',
  ),
  frames(
    'Photo frames',
    'Custom Photo Frames',
    Icons.filter_frames_outlined,
    'Your memories, framed your way.',
    'assets/images/photo_frame.jpg',
  ),
  crochet(
    'Crochet',
    'Handmade Crochet',
    Icons.spa_outlined,
    'Soft stitches, shaped by hand.',
    'assets/images/crochet_tote.jpg',
  ),
  gifts(
    'Gifts',
    'Curated Custom Gifts',
    Icons.card_giftcard_outlined,
    'Wrapped with care, sealed for them.',
    'assets/images/gift_hamper.jpg',
  ),
  decor(
    'Home decor',
    'Pottery & Block Print',
    Icons.light_outlined,
    'Sculpted & printed for sunlit corners.',
    'assets/images/ceramic_decor.jpg',
  ),
  lifestyle(
    'Lifestyle',
    'Personalized Lifestyle',
    Icons.auto_stories_outlined,
    'Small daily rituals, stamped with yours.',
    'assets/images/lifestyle_journal.jpg',
  ),
  foods(
    'Custom foods',
    'Custom Achaar, Cakes & Khakhra',
    Icons.bakery_dining_outlined,
    'Small-batch achaar, cakes, khakhra & instant mixes.',
    'assets/images/gift_hamper.jpg',
  ),
  packing(
    'Wedding packing',
    'Wedding & Trousseau Packing',
    Icons.redeem_outlined,
    'Monogrammed shagun boxes, trunks & ribbon trays.',
    'assets/images/gift_hamper.jpg',
  );

  const VeyraCategory(
    this.shortLabel,
    this.fullLabel,
    this.icon,
    this.orbitTagline,
    this.previewAsset,
  );

  final String shortLabel;
  final String fullLabel;
  final IconData icon;
  final String orbitTagline;
  final String previewAsset;

  Color get accentColor {
    switch (this) {
      case VeyraCategory.jewelry:
        return const Color(0xFFFFF0D4);
      case VeyraCategory.sarees:
        return const Color(0xFFFFDFEC);
      case VeyraCategory.frames:
        return const Color(0xFFD8F5EC);
      case VeyraCategory.crochet:
        return const Color(0xFFF2DEFC);
      case VeyraCategory.gifts:
        return const Color(0xFFFFE4DE);
      case VeyraCategory.decor:
        return const Color(0xFFDCE7FF);
      case VeyraCategory.lifestyle:
        return const Color(0xFFD5F4F7);
      case VeyraCategory.foods:
        return const Color(0xFFFFECD2);
      case VeyraCategory.packing:
        return const Color(0xFFFCE2F3);
    }
  }

  Color get vividColor {
    switch (this) {
      case VeyraCategory.jewelry:
        return const Color(0xFFF59E0B);
      case VeyraCategory.sarees:
        return const Color(0xFFE11D48);
      case VeyraCategory.frames:
        return const Color(0xFF10B981);
      case VeyraCategory.crochet:
        return const Color(0xFF7C3AED);
      case VeyraCategory.gifts:
        return const Color(0xFFF97316);
      case VeyraCategory.decor:
        return const Color(0xFF235CE0);
      case VeyraCategory.lifestyle:
        return const Color(0xFF0EA5E9);
      case VeyraCategory.foods:
        return const Color(0xFFEA580C);
      case VeyraCategory.packing:
        return const Color(0xFFEC4899);
    }
  }
}

class MakingStep {
  const MakingStep({
    required this.stepNumber,
    required this.title,
    required this.detail,
    required this.durationNote,
  });

  final int stepNumber;
  final String title;
  final String detail;
  final String durationNote;
}

class MakerDocumentary {
  const MakerDocumentary({
    required this.title,
    required this.durationLabel,
    required this.videoSummary,
    required this.thumbnailAsset,
    required this.steps,
  });

  final String title;
  final String durationLabel;
  final String videoSummary;
  final String thumbnailAsset;
  final List<MakingStep> steps;
}

class CustomizationOption {
  const CustomizationOption({
    required this.id,
    required this.groupLabel,
    required this.label,
    this.extraPriceInr = 0,
  });

  final String id;
  final String groupLabel;
  final String label;
  final int extraPriceInr;
}

class ProductReview {
  const ProductReview({
    required this.id,
    required this.authorName,
    required this.authorHandle,
    required this.rating,
    required this.comment,
    required this.dateLabel,
    required this.customNote,
    this.isVerifiedPurchase = true,
    this.photoAsset,
  });

  final String id;
  final String authorName;
  final String authorHandle;
  final double rating;
  final String comment;
  final String dateLabel;
  final String customNote;
  final bool isVerifiedPurchase;
  final String? photoAsset;
}

class FoodComplianceInfo {
  const FoodComplianceInfo({
    required this.fssaiLicenseNumber,
    required this.fssaiLicenseType,
    required this.ingredients,
    required this.allergenInfo,
    required this.shelfLife,
    required this.storageDetails,
    this.isVeg = true,
  });

  final String fssaiLicenseNumber;
  final String fssaiLicenseType;
  final String ingredients;
  final String allergenInfo;
  final String shelfLife;
  final String storageDetails;
  final bool isVeg;
}

class Creator {
  const Creator({
    required this.id,
    required this.slug,
    required this.name,
    required this.studioName,
    required this.craftType,
    required this.tagline,
    required this.bio,
    required this.location,
    required this.teamSummary,
    required this.instagramHandle,
    required this.avatarAsset,
    required this.coverAsset,
    required this.specialties,
    required this.rating,
    required this.reviewCount,
    required this.followersCount,
    required this.completedOrders,
    required this.priceFromInr,
    required this.minDeliveryDays,
    required this.maxDeliveryDays,
    required this.monthlyCapacity,
    required this.acceptsCustomOrders,
    required this.customTurnaround,
    required this.isFeatured,
    required this.verificationLevel,
    this.documentary,
    this.supportsBulkOrders = true,
    this.supportsSwatchSample = true,
    this.supportsVideoConsult = true,
    this.mapX = 0.5,
    this.mapY = 0.5,
    this.foundedYear = 'Est. 2021',
    this.materialsSummary = 'Natural fibres, small-batch dyes & hand-finished hardware',
    this.signaturePromise = 'Sketch or swatch shared before final crafting',
    this.foodCompliance,
  });

  final String id;
  final String slug;
  final String name;
  final String studioName;
  final String craftType;
  final String tagline;
  final String bio;
  final String location;
  final String teamSummary;
  final String instagramHandle;
  final String avatarAsset;
  final String coverAsset;
  final List<VeyraCategory> specialties;
  final double rating;
  final int reviewCount;
  final int followersCount;
  final int completedOrders;
  final int priceFromInr;
  final int minDeliveryDays;
  final int maxDeliveryDays;
  final int monthlyCapacity;
  final bool acceptsCustomOrders;
  final String customTurnaround;
  final bool isFeatured;
  final VerificationLevel verificationLevel;
  final MakerDocumentary? documentary;
  final bool supportsBulkOrders;
  final bool supportsSwatchSample;
  final bool supportsVideoConsult;
  final double mapX;
  final double mapY;
  final String foundedYear;
  final String materialsSummary;
  final String signaturePromise;
  final FoodComplianceInfo? foodCompliance;

  String get cityShort => location.split(',').first.trim();
  bool get hasDocumentary => documentary != null;
  bool get isFoodSeller =>
      foodCompliance != null || specialties.contains(VeyraCategory.foods);
  String get deliveryWindowLabel => '$minDeliveryDays–$maxDeliveryDays days';
}

class VeyraProduct {
  const VeyraProduct({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.craftStory,
    required this.priceInr,
    required this.category,
    required this.creatorId,
    required this.imageAssets,
    required this.rating,
    required this.reviewCount,
    required this.deliveryDays,
    required this.isExpress,
    required this.isTrending,
    required this.isNewArrival,
    required this.isForYou,
    required this.availableColors,
    required this.availableSizes,
    required this.customPrompts,
    required this.reviews,
    this.badgeText,
    this.isCustomizable = true,
    this.customizationOptions = const [],
    this.isFastShip48h = false,
    this.hasEasyExchange = true,
    this.regionTag = 'India',
    this.foodSafety,
  });

  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String craftStory;
  final int priceInr;
  final VeyraCategory category;
  final String creatorId;
  final List<String> imageAssets;
  final double rating;
  final int reviewCount;
  final String deliveryDays;
  final bool isExpress;
  final bool isTrending;
  final bool isNewArrival;
  final bool isForYou;
  final List<Color> availableColors;
  final List<String> availableSizes;
  final List<String> customPrompts;
  final List<ProductReview> reviews;
  final String? badgeText;
  final bool isCustomizable;
  final List<CustomizationOption> customizationOptions;
  final bool isFastShip48h;
  final bool hasEasyExchange;
  final String regionTag;
  final FoodComplianceInfo? foodSafety;

  int get discountPercent {
    final hash = id.codeUnits.fold<int>(0, (s, c) => s + c);
    return 14 + (hash % 15); // 14%–28% artisan direct savings vs retail
  }

  int get mrpInr {
    final raw = (priceInr / (1 - discountPercent / 100)).round();
    return ((raw + 49) ~/ 50) * 50 - 1;
  }

  int get savingsInr => (mrpInr - priceInr).clamp(0, mrpInr);

  Color get primaryVisualColor =>
      availableColors.isNotEmpty ? availableColors.first : category.vividColor;

  IconData get craftBadgeIcon {
    final lower = title.toLowerCase();
    if (lower.contains('cake') || lower.contains('cupcake')) {
      return Icons.cake_outlined;
    }
    if (lower.contains('achaar') ||
        lower.contains('pickle') ||
        lower.contains('khakhra') ||
        lower.contains('instant') ||
        lower.contains('premix')) {
      return Icons.restaurant_outlined;
    }
    if (lower.contains('packing') ||
        lower.contains('trousseau') ||
        lower.contains('shagun') ||
        lower.contains('hamper')) {
      return Icons.redeem_rounded;
    }
    if (lower.contains('shoe') || lower.contains('jutti')) {
      return Icons.directions_walk_rounded;
    }
    if (lower.contains('hair') || lower.contains('clip') || lower.contains('pin')) {
      return Icons.auto_fix_high_rounded;
    }
    if (lower.contains('shawl') || lower.contains('kurti') || lower.contains('saree')) {
      return Icons.checkroom_rounded;
    }
    if (lower.contains('pottery') ||
        lower.contains('ceramic') ||
        lower.contains('mug') ||
        lower.contains('vase')) {
      return Icons.coffee_rounded;
    }
    return category.icon;
  }
}

class StudioMotif {
  const StudioMotif({
    required this.id,
    required this.label,
    required this.symbol,
    required this.accentColor,
    required this.extraPriceInr,
  });

  final String id;
  final String label;
  final String symbol;
  final Color accentColor;
  final int extraPriceInr;
}

class PlacedStudioMotif {
  const PlacedStudioMotif({
    required this.instanceId,
    required this.motif,
    required this.relX,
    required this.relY,
  });

  final String instanceId;
  final StudioMotif motif;
  final double relX; // 0.1..0.9 normalized preview coordinates
  final double relY;

  PlacedStudioMotif copyWith({double? relX, double? relY}) {
    return PlacedStudioMotif(
      instanceId: instanceId,
      motif: motif,
      relX: relX ?? this.relX,
      relY: relY ?? this.relY,
    );
  }
}

class BagItem {
  const BagItem({
    required this.id,
    required this.product,
    required this.creatorName,
    required this.selectedSize,
    required this.selectedColor,
    required this.quantity,
    this.customNote = '',
  });

  final String id;
  final VeyraProduct product;
  final String creatorName;
  final String selectedSize;
  final Color selectedColor;
  final int quantity;
  final String customNote;

  int get bulkDiscountPercent {
    if (quantity >= 100) return 28;
    if (quantity >= 50) return 22;
    if (quantity >= 25) return 15;
    if (quantity >= 10) return 10;
    return 0;
  }

  int get effectiveUnitPriceInr =>
      (product.priceInr * (1 - bulkDiscountPercent / 100)).round();

  int get lineTotalInr => effectiveUnitPriceInr * quantity;

  int get bulkSavedInr =>
      ((product.priceInr * quantity) - lineTotalInr).clamp(0, 9999999);

  BagItem copyWith({int? quantity}) {
    return BagItem(
      id: id,
      product: product,
      creatorName: creatorName,
      selectedSize: selectedSize,
      selectedColor: selectedColor,
      quantity: quantity ?? this.quantity,
      customNote: customNote,
    );
  }
}

class TrendCollection {
  const TrendCollection({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.imageAsset,
    this.category,
    this.query = '',
    this.city,
  });

  final String id;
  final String title;
  final String subtitle;
  final String tag;
  final String imageAsset;
  final VeyraCategory? category;
  final String query;
  final String? city;
}

class LookbookBundle {
  const LookbookBundle({
    required this.id,
    required this.title,
    required this.vibe,
    required this.productIds,
    required this.discountPercent,
    required this.heroAsset,
  });

  final String id;
  final String title;
  final String vibe;
  final List<String> productIds;
  final int discountPercent;
  final String heroAsset;
}

class OrderQuote {
  const OrderQuote({
    required this.quotedPriceInr,
    required this.advanceAmountInr,
    required this.deliveryDays,
    required this.makerMessage,
    required this.createdAt,
  });

  final int quotedPriceInr;
  final int advanceAmountInr;
  final int deliveryDays;
  final String makerMessage;
  final DateTime createdAt;
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderRole,
    required this.senderName,
    required this.body,
    required this.timestampLabel,
    this.proposedPriceInr,
  });

  final String id;
  final AppRole senderRole;
  final String senderName;
  final String body;
  final String timestampLabel;
  final int? proposedPriceInr;
}

class OrderProgressUpdate {
  const OrderProgressUpdate({
    required this.id,
    required this.stage,
    required this.note,
    required this.timestampLabel,
    this.photoAsset,
  });

  final String id;
  final OrderStage stage;
  final String note;
  final String timestampLabel;
  final String? photoAsset;
}

class DisputeTicket {
  const DisputeTicket({
    required this.id,
    required this.reason,
    required this.details,
    required this.status,
    required this.createdAtLabel,
  });

  final String id;
  final String reason;
  final String details;
  final String status;
  final String createdAtLabel;
}

class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.recipientName,
    required this.phone,
    required this.addressLine,
    required this.cityPin,
  });

  final String id;
  final String label;
  final String recipientName;
  final String phone;
  final String addressLine;
  final String cityPin;
}

class CustomOrderRequest {
  const CustomOrderRequest({
    required this.id,
    required this.productTitle,
    required this.creatorId,
    required this.creatorName,
    required this.category,
    required this.selectedColor,
    required this.selectedSize,
    required this.personalText,
    required this.ideaDescription,
    required this.specialInstructions,
    required this.referenceLabels,
    required this.estimatedPriceInr,
    required this.stage,
    required this.createdAt,
    this.selectedAddOns = const [],
    this.budgetInr,
    this.deadlineLabel,
    this.isBulkOrder = false,
    this.bulkQuantity = 1,
    this.requestSwatchFirst = false,
    this.isGiftMode = false,
    this.giftReceiverAddress,
    this.giftMessage,
    this.quote,
    this.advancePaidInr = 0,
    this.paymentMethodLabel,
    this.deliveryAddress,
    this.trackingCode,
    this.messages = const [],
    this.progressUpdates = const [],
    this.dispute,
    this.reviewed = false,
    this.videoCallBooked = false,
  });

  final String id;
  final String productTitle;
  final String creatorId;
  final String creatorName;
  final VeyraCategory category;
  final Color selectedColor;
  final String selectedSize;
  final String personalText;
  final String ideaDescription;
  final String specialInstructions;
  final List<String> referenceLabels;
  final int estimatedPriceInr;
  final OrderStage stage;
  final DateTime createdAt;
  final List<String> selectedAddOns;
  final int? budgetInr;
  final String? deadlineLabel;
  final bool isBulkOrder;
  final int bulkQuantity;
  final bool requestSwatchFirst;
  final bool isGiftMode;
  final String? giftReceiverAddress;
  final String? giftMessage;
  final OrderQuote? quote;
  final int advancePaidInr;
  final String? paymentMethodLabel;
  final String? deliveryAddress;
  final String? trackingCode;
  final List<ChatMessage> messages;
  final List<OrderProgressUpdate> progressUpdates;
  final DisputeTicket? dispute;
  final bool reviewed;
  final bool videoCallBooked;

  int get finalTotalInr => quote?.quotedPriceInr ?? estimatedPriceInr;
  int get balanceDueInr => (finalTotalInr - advancePaidInr).clamp(0, finalTotalInr);

  CustomOrderRequest copyWith({
    OrderStage? stage,
    int? estimatedPriceInr,
    OrderQuote? quote,
    int? advancePaidInr,
    String? paymentMethodLabel,
    String? deliveryAddress,
    String? trackingCode,
    List<ChatMessage>? messages,
    List<OrderProgressUpdate>? progressUpdates,
    DisputeTicket? dispute,
    bool? reviewed,
    bool? videoCallBooked,
  }) {
    return CustomOrderRequest(
      id: id,
      productTitle: productTitle,
      creatorId: creatorId,
      creatorName: creatorName,
      category: category,
      selectedColor: selectedColor,
      selectedSize: selectedSize,
      personalText: personalText,
      ideaDescription: ideaDescription,
      specialInstructions: specialInstructions,
      referenceLabels: referenceLabels,
      estimatedPriceInr: estimatedPriceInr ?? this.estimatedPriceInr,
      stage: stage ?? this.stage,
      createdAt: createdAt,
      selectedAddOns: selectedAddOns,
      budgetInr: budgetInr,
      deadlineLabel: deadlineLabel,
      isBulkOrder: isBulkOrder,
      bulkQuantity: bulkQuantity,
      requestSwatchFirst: requestSwatchFirst,
      isGiftMode: isGiftMode,
      giftReceiverAddress: giftReceiverAddress,
      giftMessage: giftMessage,
      quote: quote ?? this.quote,
      advancePaidInr: advancePaidInr ?? this.advancePaidInr,
      paymentMethodLabel: paymentMethodLabel ?? this.paymentMethodLabel,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      trackingCode: trackingCode ?? this.trackingCode,
      messages: messages ?? this.messages,
      progressUpdates: progressUpdates ?? this.progressUpdates,
      dispute: dispute ?? this.dispute,
      reviewed: reviewed ?? this.reviewed,
      videoCallBooked: videoCallBooked ?? this.videoCallBooked,
    );
  }
}

class MakerStoryItem {
  const MakerStoryItem({
    required this.id,
    required this.creatorId,
    required this.caption,
    required this.imageAsset,
    required this.timeAgo,
  });

  final String id;
  final String creatorId;
  final String caption;
  final String imageAsset;
  final String timeAgo;
}

class VeyraNotification {
  const VeyraNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timeAgo,
    required this.unread,
  });

  final String id;
  final String title;
  final String body;
  final String timeAgo;
  final bool unread;
}
