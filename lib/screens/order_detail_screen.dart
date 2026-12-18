import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import '../models/veyra_models.dart';
import '../state/veyra_state.dart';
import '../theme/veyra_theme.dart';
import '../widgets/editorial_components.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final TextEditingController _chatController = TextEditingController();
  final TextEditingController _counterPriceController = TextEditingController();
  final TextEditingController _reviewController = TextEditingController();
  double _reviewRating = 5.0;
  bool _attachReviewPhoto = true;
  String _selectedPaymentMethod = 'UPI (GPay / PhonePe)';

  @override
  void dispose() {
    _chatController.dispose();
    _counterPriceController.dispose();
    _reviewController.dispose();
    super.dispose();
  }

  void _openCheckoutSheet(BuildContext context, VeyraAppState state, CustomOrderRequest order) {
    final advance = order.quote?.advanceAmountInr ?? (order.finalTotalInr * 0.4).round();
    String selectedAddr = state.savedAddresses.isNotEmpty
        ? '${state.savedAddresses.first.addressLine}, ${state.savedAddresses.first.cityPin}'
        : '402 Pearl Residency, Bandra West, Mumbai 400050';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
              child: Container(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
                decoration: const BoxDecoration(
                  color: VeyraColors.pearlWhite,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Escrow Advance Checkout',
                        style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 6),
                    Text(
                      'Advance stays protected in GIVI Escrow until delivery is confirmed.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: VeyraColors.softMist,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          _CheckoutRow('Total Quoted Price', '₹${order.finalTotalInr}'),
                          const SizedBox(height: 6),
                          _CheckoutRow('Advance Due Now (40% Escrow)', '₹$advance',
                              highlight: true),
                          const SizedBox(height: 6),
                          _CheckoutRow('Balance on Delivery', '₹${order.finalTotalInr - advance}'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text('Payment Method', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        'UPI (GPay / PhonePe)',
                        'Razorpay Cards',
                        'Netbanking',
                      ]
                          .map(
                            (m) => ChoiceChip(
                              label: Text(m),
                              selected: _selectedPaymentMethod == m,
                              onSelected: (_) => setModalState(() => _selectedPaymentMethod = m),
                              selectedColor: VeyraColors.softLavender,
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      order.isGiftMode
                          ? 'Gift Receiver Address'
                          : 'Delivery Address',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    if (order.isGiftMode &&
                        (order.giftReceiverAddress?.isNotEmpty ?? false))
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: VeyraColors.champagneGlow,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: VeyraColors.borderSoft),
                        ),
                        child: Text(order.giftReceiverAddress!),
                      )
                    else
                      ...state.savedAddresses.map(
                        (addr) {
                          final full = '${addr.addressLine}, ${addr.cityPin}';
                          final selected = selectedAddr == full;
                          return GestureDetector(
                            onTap: () => setModalState(() => selectedAddr = full),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: selected ? VeyraColors.softLavender : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: selected
                                      ? VeyraColors.irisAccent
                                      : VeyraColors.borderSoft,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    selected
                                        ? Icons.radio_button_checked
                                        : Icons.radio_button_off,
                                    size: 18,
                                    color: VeyraColors.irisAccent,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text('${addr.label}: $full',
                                        style: const TextStyle(fontSize: 12.5)),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          state.payAdvanceEscrow(
                            orderId: order.id,
                            advanceAmountInr: advance,
                            paymentMethodLabel: _selectedPaymentMethod,
                            deliveryAddress: order.giftReceiverAddress ?? selectedAddr,
                          );
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: VeyraColors.inkPrimary,
                              content: Text('₹$advance secured in GIVI Escrow!'),
                            ),
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: VeyraColors.inkPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                        child: Text('Pay ₹$advance Advance Safely'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openDisputeDialog(BuildContext context, VeyraAppState state, CustomOrderRequest order) {
    final detailsCtrl = TextEditingController();
    String reason = 'Colour / design mismatch';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
              child: Container(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
                decoration: const BoxDecoration(
                  color: VeyraColors.pearlWhite,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Raise Quality / Delivery Dispute',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 6),
                    Text(
                      'Escrow funds remain paused while GIVI mediates between you and ${order.creatorName}.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        'Colour / design mismatch',
                        'Delivery delayed',
                        'Damaged in transit',
                      ]
                          .map(
                            (r) => ChoiceChip(
                              label: Text(r),
                              selected: reason == r,
                              onSelected: (_) => setModalState(() => reason = r),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: detailsCtrl,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Describe what needs fixing or mediation...',
                        filled: true,
                        fillColor: VeyraColors.softMist,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          state.raiseDispute(
                            orderId: order.id,
                            reason: reason,
                            details: detailsCtrl.text.trim().isEmpty
                                ? 'Requested platform review of progress photos.'
                                : detailsCtrl.text.trim(),
                          );
                          Navigator.of(ctx).pop();
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFB33A5A),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                        child: const Text('Submit Dispute & Pause Escrow'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = VeyraScope.of(context);
    final order = state.orderById(widget.orderId);
    if (order == null) {
      return Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Order not found • Go back'),
          ),
        ),
      );
    }

    final currentStageIdx = OrderStage.values.indexOf(order.stage);

    return Scaffold(
      backgroundColor: VeyraColors.pageBgOf(context),
      body: Container(
        decoration: BoxDecoration(gradient: VeyraColors.pageGradientOf(context)),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
                  child: Row(
                    children: [
                      GlassPillButton(
                        icon: Icons.arrow_back_rounded,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ORDER ${order.id}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.5,
                                color: VeyraColors.irisAccent,
                              ),
                            ),
                            Text(
                              order.productTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ],
                        ),
                      ),
                      if (order.dispute == null)
                        TextButton.icon(
                          onPressed: () => _openDisputeDialog(context, state, order),
                          icon: const Icon(Icons.support_agent_rounded, size: 16),
                          label: const Text('Dispute'),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            // 6-Stage Order Tracking Stepper
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: VeyraColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: VeyraColors.borderOf(context)),
                    boxShadow: VeyraShadows.softFloat,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text('Live Order Tracking',
                                style: Theme.of(context).textTheme.titleMedium),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: VeyraColors.softLavender,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              order.stage.label,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: VeyraColors.irisAccent,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(order.stage.subtitle,
                          style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 16),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(OrderStage.values.length, (i) {
                            final st = OrderStage.values[i];
                            final reached = i <= currentStageIdx;
                            return Row(
                              children: [
                                Column(
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: reached
                                            ? VeyraColors.irisAccent
                                            : VeyraColors.softMist,
                                      ),
                                      child: Icon(
                                        reached ? Icons.check_rounded : Icons.circle,
                                        size: reached ? 14 : 6,
                                        color:
                                            reached ? Colors.white : VeyraColors.inkMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      st.label,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight:
                                            reached ? FontWeight.w700 : FontWeight.w500,
                                        color: reached
                                            ? VeyraColors.inkPrimary
                                            : VeyraColors.inkMuted,
                                      ),
                                    ),
                                  ],
                                ),
                                if (i < OrderStage.values.length - 1)
                                  Container(
                                    width: 26,
                                    height: 2,
                                    margin: const EdgeInsets.only(bottom: 16, left: 4, right: 4),
                                    color: i < currentStageIdx
                                        ? VeyraColors.irisAccent
                                        : VeyraColors.borderSoft,
                                  ),
                              ],
                            );
                          }),
                        ),
                      ),
                      if (order.trackingCode != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: VeyraColors.softMist,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.local_shipping_outlined,
                                  size: 16, color: VeyraColors.irisAccent),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Shiprocket Tracking: ${order.trackingCode}',
                                  style: const TextStyle(
                                      fontSize: 12, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            // Dispute Banner if raised
            if (order.dispute != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDF0F3),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFF2C2CF)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dispute ${order.dispute!.id} • ${order.dispute!.status}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF9C294A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text('${order.dispute!.reason}: ${order.dispute!.details}'),
                      ],
                    ),
                  ),
                ),
              ),

            // Quote & Escrow Payment Card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: VeyraColors.softLavenderWash,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: Colors.white, width: 1.5),
                    boxShadow: VeyraShadows.softFloat,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text('Quote & Escrow Summary',
                                style: Theme.of(context).textTheme.titleMedium),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '₹${order.finalTotalInr}',
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: VeyraColors.inkPrimary,
                            ),
                          ),
                        ],
                      ),
                      if (order.quote != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          '${order.creatorName}: "${order.quote!.makerMessage}"',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Estimated delivery: ${order.quote!.deliveryDays} days • Escrow Paid: ₹${order.advancePaidInr} • Balance Due: ₹${order.balanceDueInr}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: VeyraColors.irisAccent,
                          ),
                        ),
                      ] else ...[
                        const SizedBox(height: 6),
                        Text(
                          'Awaiting quote from ${order.creatorName}. (Tip: You can send a quote right now from Maker Studio Portal or test an instant quote below.)',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () {
                            state.sendMakerQuote(
                              orderId: order.id,
                              quotedPriceInr: order.estimatedPriceInr,
                              deliveryDays: 14,
                              makerMessage:
                                  'Confirmed availability! Happy to craft this to your palette.',
                            );
                          },
                          icon: const Icon(Icons.request_quote_outlined, size: 16),
                          label: const Text('Simulate Maker Quote'),
                        ),
                      ],
                      if (order.stage == OrderStage.quoted) ...[
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: () => _openCheckoutSheet(context, state, order),
                            style: FilledButton.styleFrom(
                              backgroundColor: VeyraColors.inkPrimary,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                            child: Text(
                              'Accept Quote & Pay Advance (₹${order.quote?.advanceAmountInr ?? (order.finalTotalInr * 0.4).round()})',
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            // Progress Photos Timeline + Demo Progression Controls
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: VeyraColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: VeyraColors.borderOf(context)),
                    boxShadow: VeyraShadows.softFloat,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text('Making Progress Photos',
                                style: Theme.of(context).textTheme.titleMedium),
                          ),
                          if (order.stage == OrderStage.advancePaid ||
                              order.stage == OrderStage.inMaking ||
                              order.stage == OrderStage.shipped)
                            TextButton(
                              onPressed: () {
                                final next = order.stage == OrderStage.advancePaid
                                    ? OrderStage.inMaking
                                    : order.stage == OrderStage.inMaking
                                        ? OrderStage.shipped
                                        : OrderStage.delivered;
                                state.postOrderProgress(
                                  orderId: order.id,
                                  nextStage: next,
                                  note: next == OrderStage.inMaking
                                      ? 'Work started in studio — shade & motif swatch attached.'
                                      : next == OrderStage.shipped
                                          ? 'Packed & shipped via Shiprocket!'
                                          : 'Marked delivered! Escrow released to maker.',
                                  photoAsset: next == OrderStage.inMaking
                                      ? order.category.previewAsset
                                      : null,
                                  trackingCode: next == OrderStage.shipped
                                      ? 'SR-IN-${DateTime.now().millisecondsSinceEpoch % 9999999}'
                                      : null,
                                );
                              },
                              child: Text(
                                order.stage == OrderStage.shipped
                                    ? 'Confirm Delivery'
                                    : 'Preview Next Update',
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (order.progressUpdates.isEmpty)
                        Text(
                          'Maker progress photos and Shiprocket tracking updates will appear here once advance is paid.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        )
                      else
                        ...order.progressUpdates.map(
                          (u) => Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: VeyraColors.softMist,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (u.photoAsset != null) ...[
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: SizedBox(
                                      width: 58,
                                      height: 58,
                                      child: VeyraAssetImage(assetPath: u.photoAsset!),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${u.stage.label} • ${u.timestampLabel}',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: VeyraColors.irisAccent,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(u.note,
                                          style: Theme.of(context).textTheme.bodyMedium),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            // Chat, Price Negotiation & Video Call Consultation
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: VeyraColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: VeyraColors.borderOf(context)),
                    boxShadow: VeyraShadows.softFloat,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text('Maker Chat & Price Negotiation',
                                style: Theme.of(context).textTheme.titleMedium),
                          ),
                          OutlinedButton.icon(
                            onPressed: order.videoCallBooked
                                ? null
                                : () {
                                    state.bookVideoConsultation(
                                        order.id, 'Tomorrow 5:00 PM');
                                  },
                            icon: const Icon(Icons.videocam_outlined, size: 16),
                            label: Text(
                                order.videoCallBooked ? 'Call Booked' : 'Video Call'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (order.messages.isEmpty)
                        Text(
                          'Start chatting with ${order.creatorName} about colours, measurements, or price negotiation.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        )
                      else
                        ...order.messages.map(
                          (m) {
                            final isCustomer = m.senderRole == AppRole.customer;
                            return Align(
                              alignment: isCustomer
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 10),
                                constraints: const BoxConstraints(maxWidth: 320),
                                decoration: BoxDecoration(
                                  color: isCustomer
                                      ? VeyraColors.inkPrimary
                                      : VeyraColors.softMist,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${m.senderName} • ${m.timestampLabel}',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: isCustomer
                                            ? Colors.white70
                                            : VeyraColors.inkMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      m.body,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: isCustomer
                                            ? Colors.white
                                            : VeyraColors.inkPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _chatController,
                              decoration: InputDecoration(
                                hintText: 'Message or propose custom changes...',
                                filled: true,
                                fillColor: VeyraColors.softMist,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 10),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(99),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 84,
                            child: TextField(
                              controller: _counterPriceController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                hintText: '₹ Offer',
                                filled: true,
                                fillColor: VeyraColors.softMist,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 10),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(99),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          IconButton.filled(
                            onPressed: () {
                              final offer =
                                  int.tryParse(_counterPriceController.text.trim());
                              final msgText = _chatController.text.trim();
                              final combined = offer != null
                                  ? '${msgText.isEmpty ? "Counter offer proposed" : msgText} (Offer: ₹$offer)'
                                  : msgText;
                              if (combined.isEmpty) return;
                              state.sendChatMessage(
                                orderId: order.id,
                                senderRole: AppRole.customer,
                                body: combined,
                                proposedPriceInr: offer,
                              );
                              _chatController.clear();
                              _counterPriceController.clear();
                            },
                            style: IconButton.styleFrom(
                              backgroundColor: VeyraColors.irisAccent,
                            ),
                            icon: const Icon(Icons.send_rounded, size: 18),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Verified Purchase Review Form (Unlocked only when Delivered!)
            if (order.stage == OrderStage.delivered)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 48),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: VeyraColors.borderSoft),
                      boxShadow: VeyraShadows.softFloat,
                    ),
                    child: order.reviewed
                        ? const Row(
                            children: [
                              Icon(Icons.verified_rounded, color: VeyraColors.irisAccent),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Verified Purchase Review published on the maker’s storefront!',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Leave a Verified Purchase Review',
                                  style: Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 8),
                              Row(
                                children: List.generate(5, (i) {
                                  final starVal = i + 1.0;
                                  return IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(minWidth: 32),
                                    onPressed: () =>
                                        setState(() => _reviewRating = starVal),
                                    icon: Icon(
                                      starVal <= _reviewRating
                                          ? Icons.star_rounded
                                          : Icons.star_border_rounded,
                                      color: VeyraColors.irisAccent,
                                    ),
                                  );
                                }),
                              ),
                              TextField(
                                controller: _reviewController,
                                maxLines: 2,
                                decoration: InputDecoration(
                                  hintText:
                                      'How did the colour, stitching, and packaging turn out?',
                                  filled: true,
                                  fillColor: VeyraColors.softMist,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(18),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              SwitchListTile.adaptive(
                                contentPadding: EdgeInsets.zero,
                                value: _attachReviewPhoto,
                                onChanged: (v) => setState(() => _attachReviewPhoto = v),
                                title: const Text('Attach delivery photo for social proof',
                                    style: TextStyle(fontSize: 13)),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  onPressed: () {
                                    if (_reviewController.text.trim().isEmpty) return;
                                    state.submitVerifiedReview(
                                      orderId: order.id,
                                      rating: _reviewRating,
                                      comment: _reviewController.text,
                                      photoAsset: _attachReviewPhoto
                                          ? order.category.previewAsset
                                          : null,
                                    );
                                  },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: VeyraColors.inkPrimary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                  ),
                                  child: const Text('Publish Verified Review'),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CheckoutRow extends StatelessWidget {
  const _CheckoutRow(this.label, this.value, {this.highlight = false});

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
              color: VeyraColors.inkPrimary,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: highlight ? VeyraColors.irisAccent : VeyraColors.inkPrimary,
          ),
        ),
      ],
    );
  }
}
