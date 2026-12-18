import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:veyra/data/veyra_data.dart';
import 'package:veyra/main.dart';
import 'package:veyra/screens/creator_storefront_screen.dart';
import 'package:veyra/screens/order_detail_screen.dart';
import 'package:veyra/screens/product_detail_screen.dart';
import 'package:veyra/screens/seller_dashboard_screen.dart';
import 'package:veyra/state/veyra_state.dart';
import 'package:veyra/theme/veyra_theme.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('VEYRA mobile shell renders all 5 tabs and editorial sections cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const VeyraApp());
    await tester.pump(const Duration(milliseconds: 400));

    // Verify separate Customer vs Brand Owner Login screen with Gmail linking
    expect(find.text('Welcome to GIVI'), findsOneWidget);
    expect(find.text('I’m a Customer'), findsOneWidget);
    expect(find.text('I’m a Brand Owner'), findsOneWidget);
    expect(find.text('Continue with Google (Link Gmail)'), findsOneWidget);

    // Verify Brand Owner onboarding form validation before signing in
    await tester.tap(find.text('I’m a Brand Owner'));
    await tester.pump();
    await tester.tap(find.text('New? Create account'));
    await tester.pump();
    await tester.ensureVisible(find.text('Register Studio & Open Portal'));
    await tester.tap(find.text('Register Studio & Open Portal'));
    await tester.pump();
    expect(find.text('Enter your studio or brand name.'), findsOneWidget);
    await tester.ensureVisible(find.text('I’m a Customer'));
    await tester.pump();
    await tester.tap(find.text('I’m a Customer'));
    await tester.pump();
    await tester.ensureVisible(find.text('Continue with Google (Link Gmail)'));
    await tester.pump();

    // Verify Gmail OAuth / OTP verification sheet opens honestly
    await tester.tap(find.text('Continue with Google (Link Gmail)'));
    await tester.pumpAndSettle();
    expect(find.text('Verify & Attach Gmail Account'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await tester.pumpAndSettle();

    // Sign in via validated Customer Account form
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name *'),
      'Ananya Sharma',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Gmail / Email Address *'),
      'ananya.sharma@gmail.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Mobile Number (10 digits) *'),
      '9820144120',
    );
    await tester.ensureVisible(find.text('Create Customer Account'));
    await tester.pump();
    await tester.tap(find.text('Create Customer Account'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('THE MARKETPLACE FOR ONE-OF-ONES'), findsOneWidget);
    expect(
      find.text('Seven little worlds in orbit. Pick one to step inside.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('orbit_shopping_bag')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('orbit_shopping_bag')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('orbit_shopping_bag')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Your GIVI Bag (0)'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -900));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('SEASONAL OFFERS'), findsOneWidget);

    for (var i = 0;
        i < 8 && find.text('MEET THE MAKERS').evaluate().isEmpty;
        i++) {
      await tester.dragFrom(const Offset(195, 280), const Offset(0, -420));
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(find.text('MEET THE MAKERS'), findsOneWidget);
    expect(find.text('Studio Aarohi'), findsWidgets);

    // Navigate to Explore & verify Maker-first + Synonym search
    await tester.tap(find.text('Explore').last);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Curated Worlds of Craft'), findsOneWidget);
    expect(find.text('Narmada Looms'), findsWidgets);

    await tester.enterText(find.byType(TextField).first, 'customizable sari');
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Narmada Looms'), findsWidgets);

    // Verify custom foods (achaar, cake, khakhra) and wedding packing search
    await tester.enterText(find.byType(TextField).first, 'achaar');
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining('Achaar'), findsWidgets);

    await tester.enterText(find.byType(TextField).first, 'shagun packing');
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining('Shagun'), findsWidgets);

    // Navigate to Create (Customization Studio) & test Drag-and-Drop Motif Canvas
    await tester.tap(find.text('Create'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Co-Create Your Piece'), findsOneWidget);
    expect(find.textContaining('Drag & Drop Motifs onto Canvas'), findsOneWidget);
    await tester.tap(find.textContaining('Jaipur Lotus').first);
    await tester.pump();
    expect(find.textContaining('1 motifs'), findsOneWidget);

    // Navigate to Wishlist
    await tester.tap(find.text('Wishlist'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Your Curated Wishlist'), findsOneWidget);

    // Navigate to Profile & test Customer Account, honest Gmail status & full Shopping Settings
    await tester.tap(find.text('Profile'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('ananya.sharma@gmail.com • Unverified'), findsOneWidget);
    expect(find.text('Coupons & Offers'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Dark Mode'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Dark Mode'), findsOneWidget);
    expect(find.text('Order & Delivery Alerts'), findsOneWidget);

    await tester.tap(find.text('Dark Mode'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Dark Mode'), findsOneWidget);
  });

  testWidgets('VEYRA desktop layout renders Bento trending & spotlight without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const VeyraApp(initialAuthenticated: true));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('THE MARKETPLACE FOR ONE-OF-ONES'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Wildflower Hand-Painted Saree'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Wildflower Hand-Painted Saree'), findsOneWidget);
    expect(find.text('Iris Meadow Crochet Daisy Tote'), findsWidgets);
  });

  testWidgets(
      'Storefront, Documentary pending state, Bag, Order Detail & Seller Portal render cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = VeyraAppState(initialAuthenticated: true);
    await tester.pumpWidget(
      VeyraScope(
        state: state,
        child: MaterialApp(
          theme: VeyraTheme.build(),
          home: ProductDetailScreen(product: VeyraData.products.first),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Make It Yours'), findsOneWidget);
    expect(find.text('Add to Bag'), findsOneWidget);
    expect(find.text('Size Guide'), findsOneWidget);

    // Test Pincode Checker + Gift Wrap + Coupon in Shopping Bag
    await tester.ensureVisible(find.text('Check'));
    await tester.pump();
    await tester.tap(find.text('Check'));
    await tester.pump();
    expect(find.textContaining('Serviceable to PIN 302001'), findsOneWidget);

    // Test Bulk Orders card on Product Detail
    await tester.ensureVisible(
        find.text('Bulk, Wedding & Corporate Orders'));
    await tester.pump();
    await tester.tap(find.text('Bulk, Wedding & Corporate Orders'));
    await tester.pump();
    expect(find.text('Wedding Favors'), findsOneWidget);
    expect(find.text('Add Bulk to Bag'), findsOneWidget);

    await tester.tap(find.text('Add to Bag'));
    await tester.pumpAndSettle();
    expect(find.text('Your GIVI Bag (1)'), findsOneWidget);
    await tester.tap(find.text('GIVI10'));
    await tester.pump();
    expect(find.text('Coupon (GIVI10)'), findsOneWidget);
    await tester.ensureVisible(find.textContaining('Silk Potli'));
    await tester.tap(find.textContaining('Silk Potli'));
    await tester.pump();
    expect(find.text('Silk Potli Gift Wrap'), findsOneWidget);
    Navigator.of(tester.element(find.text('Your GIVI Bag (1)'))).pop();
    await tester.pumpAndSettle();

    // Test Neerja Blue Pottery (Jaipur Pottery) brand page
    final neerja = state.creatorById('c_neerja');
    await tester.pumpWidget(
      VeyraScope(
        state: state,
        child: MaterialApp(
          theme: VeyraTheme.build(),
          home: CreatorStorefrontScreen(
            key: ValueKey(neerja.id),
            creator: neerja,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Neerja Blue Pottery'), findsOneWidget);

    // Test Food Seller Storefront & Food Product Detail FSSAI compliance
    final achaarSeller = state.creatorById('c_achaar');
    await tester.pumpWidget(
      VeyraScope(
        state: state,
        child: MaterialApp(
          theme: VeyraTheme.build(),
          home: CreatorStorefrontScreen(
            key: ValueKey(achaarSeller.id),
            creator: achaarSeller,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('FSSAI Verified'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('FSSAI Verification & Food Safety'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('Allergen Information'), findsOneWidget);
    expect(find.text('Shelf Life'), findsOneWidget);
    expect(find.text('Storage Details'), findsOneWidget);

    // Test Kalamkari Kala Ghar documentary pending state & Brand House Profile
    final kalamkari = state.creatorById('c_kalamkari');
    await tester.pumpWidget(
      VeyraScope(
        state: state,
        child: MaterialApp(
          theme: VeyraTheme.build(),
          home: CreatorStorefrontScreen(
            key: ValueKey(kalamkari.id),
            creator: kalamkari,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Kalamkari Kala Ghar'), findsOneWidget);
    expect(find.text('Documentary coming soon'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('BRAND HOUSE PROFILE'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('BRAND HOUSE PROFILE'), findsOneWidget);

    // Test Banaras Baithak brand page
    final banaras = state.creatorById('c_banaras');
    await tester.pumpWidget(
      VeyraScope(
        state: state,
        child: MaterialApp(
          theme: VeyraTheme.build(),
          home: CreatorStorefrontScreen(
            key: ValueKey(banaras.id),
            creator: banaras,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Banaras Baithak'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('BRAND HOUSE PROFILE'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('BRAND HOUSE PROFILE'), findsOneWidget);

    // Test Order Detail Screen (tracking, quote, chat)
    await tester.pumpWidget(
      VeyraScope(
        state: state,
        child: MaterialApp(
          theme: VeyraTheme.build(),
          home: const OrderDetailScreen(orderId: 'ORD-9041'),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Live Order Tracking'), findsOneWidget);

    // Test Seller Portal Screen
    await tester.pumpWidget(
      VeyraScope(
        state: state,
        child: MaterialApp(
          theme: VeyraTheme.build(),
          home: const SellerDashboardScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('MAKER STUDIO'), findsOneWidget);
  });
}
