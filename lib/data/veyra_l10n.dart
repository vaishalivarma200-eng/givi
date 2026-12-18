import '../models/veyra_models.dart';

class VeyraL10n {
  VeyraL10n._();

  static String of(AppLanguage lang, String key) {
    if (lang == AppLanguage.en) {
      return _en[key] ?? key;
    }
    return _hi[key] ?? _en[key] ?? key;
  }

  static const Map<String, String> _en = {
    'hero_eyebrow': 'THE MARKETPLACE FOR ONE-OF-ONES',
    'hero_title_1': 'Your\nImagination,\n',
    'hero_title_accent': 'Made Real.',
    'hero_subtitle': 'Discover verified makers. Customize anything. Track every stitch.',
    'explore': 'Explore',
    'start_custom': 'Start a custom order',
    'search_hint': 'Search customizable sarees, crochet, makers...',
    'trending_eyebrow': 'RIGHT NOW',
    'trending_title': 'Trending',
    'trending_accent': 'custom creations',
    'see_all': 'See all',
    'makers_eyebrow': 'MEET THE MAKERS',
    'makers_title': 'Featured',
    'makers_accent': 'independent creators',
    'visit_storefront': 'Visit storefront',
    'stories_title': 'Behind the Loom',
    'craft_map_title': 'India Craft Map',
    'compare_makers': 'Compare',
    'customizable_only': 'Customizable only',
    'seller_mode': 'Maker Studio Portal',
    'customer_mode': 'Customer Marketplace',
    'home_tab': 'Home',
    'explore_tab': 'Explore',
    'create_tab': 'Create',
    'wishlist_tab': 'Wishlist',
    'profile_tab': 'Profile',
  };

  static const Map<String, String> _hi = {
    'hero_eyebrow': 'कस्टमाइज़्ड क्राफ्ट का बाज़ार',
    'hero_title_1': 'आपकी\nकल्पना,\n',
    'hero_title_accent': 'साकार हुई।',
    'hero_subtitle': 'वेरीफाइड निर्माताओं को खोजें, अपने हिसाब से बनवाएं और हर स्टेप ट्रैक करें।',
    'explore': 'खोजें',
    'start_custom': 'कस्टम ऑर्डर शुरू करें',
    'search_hint': 'कस्टमाइज़ साड़ी, क्रोशिया, या निर्माता खोजें...',
    'trending_eyebrow': 'अभी ट्रेंडिंग',
    'trending_title': 'लोकप्रिय',
    'trending_accent': 'कस्टम कृतियाँ',
    'see_all': 'सभी देखें',
    'makers_eyebrow': 'कारीगरों से मिलें',
    'makers_title': 'चुनिंदा',
    'makers_accent': 'स्वतंत्र निर्माता',
    'visit_storefront': 'स्टोरफ्रंट देखें',
    'stories_title': 'करघे के पीछे',
    'craft_map_title': 'भारत क्राफ्ट मैप',
    'compare_makers': 'तुलना करें',
    'customizable_only': 'केवल कस्टमाइज़ेबल',
    'seller_mode': 'निर्माता स्टूडियो पोर्टल',
    'customer_mode': 'ग्राहक मार्केटप्लेस',
    'home_tab': 'होम',
    'explore_tab': 'खोजें',
    'create_tab': 'बनाएं',
    'wishlist_tab': 'पसंद',
    'profile_tab': 'प्रोफ़ाइल',
  };
}

