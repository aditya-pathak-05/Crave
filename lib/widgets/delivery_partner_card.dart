import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/store_models.dart';
import '../theme/app_theme.dart';

class SafalStaffProfile {
  const SafalStaffProfile({
    required this.name,
    required this.initials,
    required this.maskedPhone,
    required this.copyablePhone,
  });

  final String name;
  final String initials;
  final String maskedPhone;
  final String copyablePhone;

  static const List<SafalStaffProfile> _riders = [
    SafalStaffProfile(
      name: 'Ramesh Bhaiya',
      initials: 'RB',
      maskedPhone: '+91 98112 45XX9',
      copyablePhone: '+91 98112 45819',
    ),
    SafalStaffProfile(
      name: 'Suresh Bhaiya',
      initials: 'SB',
      maskedPhone: '+91 98104 32XX4',
      copyablePhone: '+91 98104 32764',
    ),
    SafalStaffProfile(
      name: 'Mukesh Bhaiya',
      initials: 'MB',
      maskedPhone: '+91 99108 61XX2',
      copyablePhone: '+91 99108 61452',
    ),
  ];

  static const SafalStaffProfile counter = SafalStaffProfile(
    name: 'Safal Counter',
    initials: 'SC',
    maskedPhone: '+91 11 2500 94XX',
    copyablePhone: '+91 11 2500 9410',
  );

  static SafalStaffProfile forOrder(PlacedOrderSummary order) {
    if (order.fulfillmentMode == FulfillmentMode.pickup) return counter;
    final digits = int.tryParse(
          order.orderCode.replaceAll(RegExp(r'[^0-9]'), ''),
        ) ??
        0;
    return _riders[digits % _riders.length];
  }
}

/// Compact Delivery Bhaiya / Safal Counter contact card placed below the 3-step tracker.
class DeliveryPartnerCard extends StatelessWidget {
  const DeliveryPartnerCard({
    super.key,
    required this.order,
  });

  final PlacedOrderSummary order;

  @override
  Widget build(BuildContext context) {
    final isDelivery = order.fulfillmentMode == FulfillmentMode.delivery;
    final staff = SafalStaffProfile.forOrder(order);
    final dropName = order.dropSpot?.label ?? 'Drop Point';
    final awayMins = order.etaMinutes <= 0 ? 4 : (order.etaMinutes ~/ 2).clamp(2, 8);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.coolGrey,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.hairline),
                ),
                alignment: Alignment.center,
                child: isDelivery
                    ? Text(
                        staff.initials,
                        style: AppTypography.heading(fontSize: 13.5),
                      )
                    : const Icon(
                        Icons.storefront_rounded,
                        size: 20,
                        color: AppColors.inkBlack,
                      ),
              ),
              Positioned(
                right: -1,
                bottom: -1,
                child: Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: AppColors.safalGreen,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.canvas, width: 1.8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isDelivery ? staff.name : 'Contact Safal Counter',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.heading(fontSize: 13.5),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(
                      Icons.verified_rounded,
                      size: 13,
                      color: AppColors.safalGreen,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        isDelivery
                            ? 'Safal Campus Staff • Verified'
                            : 'Counter #1 • Verified',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  isDelivery
                      ? 'Heading to $dropName • ~$awayMins min away'
                      : 'Order #${order.orderCode} • Ready at pickup desk',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.safalGreen,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Tooltip(
            message: 'Quick Chat',
            child: Material(
              color: AppColors.canvas,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: () => QuickChatSheet.show(
                  context,
                  order: order,
                  staffName: staff.name,
                ),
                customBorder: const CircleBorder(),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.hairline),
                  ),
                  child: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 18,
                    color: AppColors.inkBlack,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Tooltip(
            message: 'Call ${staff.name}',
            child: Material(
              color: AppColors.safalGreen,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: () => CallStaffSheet.show(
                  context,
                  staff: staff,
                  orderCode: order.orderCode,
                ),
                customBorder: const CircleBorder(),
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    Icons.call_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatMessage {
  const _ChatMessage({
    required this.text,
    required this.isFromStudent,
  });

  final String text;
  final bool isFromStudent;
}

/// Interactive Quick-Chat bottom sheet with 1-tap campus chips and simulated auto-reply.
class QuickChatSheet extends StatefulWidget {
  const QuickChatSheet({
    super.key,
    required this.order,
    required this.staffName,
  });

  final PlacedOrderSummary order;
  final String staffName;

  static Future<void> show(
    BuildContext context, {
    required PlacedOrderSummary order,
    required String staffName,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 540),
      builder: (_) => QuickChatSheet(order: order, staffName: staffName),
    );
  }

  @override
  State<QuickChatSheet> createState() => _QuickChatSheetState();
}

class _QuickChatSheetState extends State<QuickChatSheet> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  final List<_ChatMessage> _messages = <_ChatMessage>[];
  Timer? _replyTimer;
  bool _isStaffTyping = false;

  static const List<String> _quickChips = [
    'Standing at the Drop Point',
    'Coming in 2 mins',
    'Call when you reach',
    'Leave at the gate',
  ];

  @override
  void initState() {
    super.initState();
    final isDelivery = widget.order.fulfillmentMode == FulfillmentMode.delivery;
    _messages.add(
      _ChatMessage(
        text: isDelivery
            ? 'Namaste! Order #${widget.order.orderCode} leke ${widget.order.dropSpot?.label ?? 'Drop Point'} aa raha hoon.'
            : 'Namaste! Order #${widget.order.orderCode} counter pe check ho gaya hai.',
        isFromStudent: false,
      ),
    );
  }

  @override
  void dispose() {
    _replyTimer?.cancel();
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _pickAutoReply(String sentText) {
    final lower = sentText.toLowerCase();
    if (lower.contains('call')) {
      return 'Okay, call kar dunga pahunch ke 👍';
    }
    if (lower.contains('gate')) {
      return 'Bilkul, gate par hi deliver kar dunga.';
    }
    if (lower.contains('standing') || lower.contains('drop point')) {
      return 'Ji, bas 2 min mein pahunch raha hoon 👍';
    }
    if (lower.contains('2 min') || lower.contains('coming')) {
      return 'Koi baat nahi, main wait kar raha hoon.';
    }
    return 'Ji, samajh gaya! Bas 2 min mein milte hain 👍';
  }

  void _sendMessage(String rawText) {
    final text = rawText.trim();
    if (text.isEmpty) return;

    _inputController.clear();
    setState(() {
      _messages.add(_ChatMessage(text: text, isFromStudent: true));
      _isStaffTyping = true;
    });
    _scrollToBottom();

    _replyTimer?.cancel();
    _replyTimer = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      setState(() {
        _isStaffTyping = false;
        _messages.add(
          _ChatMessage(
            text: _pickAutoReply(text),
            isFromStudent: false,
          ),
        );
      });
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 540),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.hairline,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 10, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Message ${widget.staffName} • #${widget.order.orderCode}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.heading(fontSize: 15.5),
                        ),
                        Text(
                          'Quick ping for campus pickup & delivery',
                          style: AppTypography.body(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                shrinkWrap: true,
                itemCount: _messages.length + (_isStaffTyping ? 1 : 0),
                itemBuilder: (context, index) {
                  if (_isStaffTyping && index == _messages.length) {
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(top: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.coolGrey,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          '${widget.staffName} is typing...',
                          style: AppTypography.body(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  }

                  final msg = _messages[index];
                  return Align(
                    alignment: msg.isFromStudent
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 280),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: msg.isFromStudent
                              ? AppColors.inkBlack
                              : AppColors.coolGrey,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          msg.text,
                          style: AppTypography.body(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: msg.isFromStudent
                                ? Colors.white
                                : AppColors.inkBlack,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _quickChips.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final chip = _quickChips[index];
                  return ActionChip(
                    backgroundColor: AppColors.coolGrey,
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusPill,
                      ),
                    ),
                    label: Text(
                      chip,
                      style: AppTypography.body(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkBlack,
                      ),
                    ),
                    onPressed: () => _sendMessage(chip),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inputController,
                        textInputAction: TextInputAction.send,
                        onSubmitted: _sendMessage,
                        decoration: const InputDecoration(
                          isDense: true,
                          hintText: 'Type a quick note...',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: AppColors.safalGreen,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: () => _sendMessage(_inputController.text),
                        customBorder: const CircleBorder(),
                        child: const SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(
                            Icons.send_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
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

/// Interactive Call Confirmation & Live Simulated Call Bottom Sheet.
class CallStaffSheet extends StatefulWidget {
  const CallStaffSheet({
    super.key,
    required this.staff,
    required this.orderCode,
  });

  final SafalStaffProfile staff;
  final String orderCode;

  static Future<void> show(
    BuildContext context, {
    required SafalStaffProfile staff,
    required String orderCode,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 480),
      builder: (_) => CallStaffSheet(staff: staff, orderCode: orderCode),
    );
  }

  @override
  State<CallStaffSheet> createState() => _CallStaffSheetState();
}

class _CallStaffSheetState extends State<CallStaffSheet> {
  bool _inCall = false;
  bool _isConnected = false;
  bool _isMuted = false;
  bool _isSpeaker = false;
  int _elapsedSeconds = 0;

  Timer? _connectTimer;
  Timer? _tickTimer;

  @override
  void dispose() {
    _connectTimer?.cancel();
    _tickTimer?.cancel();
    super.dispose();
  }

  void _startCall() {
    HapticFeedback.lightImpact();
    setState(() {
      _inCall = true;
      _isConnected = false;
      _elapsedSeconds = 0;
    });

    _connectTimer?.cancel();
    _connectTimer = Timer(const Duration(milliseconds: 1100), () {
      if (!mounted) return;
      setState(() {
        _isConnected = true;
        _elapsedSeconds = 1;
      });
      _tickTimer?.cancel();
      _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() => _elapsedSeconds += 1);
      });
    });
  }

  void _endCall() {
    _connectTimer?.cancel();
    _tickTimer?.cancel();
    Navigator.of(context).pop();
  }

  String _formatDuration(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: _inCall ? _buildLiveCallOverlay() : _buildCallConfirmView(),
        ),
      ),
    );
  }

  Widget _buildCallConfirmView() {
    return Column(
      key: const ValueKey<String>('confirm'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 38,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.hairline,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: const BoxDecoration(
                color: AppColors.coolGrey,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                widget.staff.initials,
                style: AppTypography.heading(fontSize: 16),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.staff.name,
                    style: AppTypography.heading(fontSize: 17),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${widget.staff.maskedPhone} • #${widget.orderCode}',
                    style: AppTypography.body(fontSize: 12.5),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(text: widget.staff.copyablePhone),
                  );
                  if (!mounted) return;
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text('Phone number copied to clipboard'),
                      ),
                    );
                },
                icon: const Icon(Icons.copy_rounded, size: 17),
                label: const Text('Copy Number'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: _startCall,
                icon: const Icon(Icons.call_rounded, size: 18),
                label: const Text('Call Now'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLiveCallOverlay() {
    return Column(
      key: const ValueKey<String>('active_call'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.hairline,
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          ),
        ),
        const SizedBox(height: 20),
        Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            color: AppColors.primaryGreenTint,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.safalGreen.withAlpha(80),
              width: 2,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            widget.staff.initials,
            style: AppTypography.heading(
              fontSize: 22,
              color: AppColors.safalGreen,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          widget.staff.name,
          style: AppTypography.heading(fontSize: 19),
        ),
        const SizedBox(height: 4),
        Text(
          _isConnected
              ? _formatDuration(_elapsedSeconds)
              : 'Calling ${widget.staff.name}...',
          style: AppTypography.price(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: _isConnected ? AppColors.safalGreen : AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _CallControlButton(
              icon: _isMuted ? Icons.mic_off_rounded : Icons.mic_none_rounded,
              label: _isMuted ? 'Muted' : 'Mute',
              isActive: _isMuted,
              onTap: () => setState(() => _isMuted = !_isMuted),
            ),
            _CallControlButton(
              icon: _isSpeaker
                  ? Icons.volume_up_rounded
                  : Icons.volume_down_rounded,
              label: 'Speaker',
              isActive: _isSpeaker,
              onTap: () => setState(() => _isSpeaker = !_isSpeaker),
            ),
            InkWell(
              onTap: _endCall,
              borderRadius: BorderRadius.circular(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: const BoxDecoration(
                      color: AppColors.amulRed,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.call_end_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'End Call',
                    style: AppTypography.body(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.amulRed,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CallControlButton extends StatelessWidget {
  const _CallControlButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: isActive ? AppColors.inkBlack : AppColors.coolGrey,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 54,
              height: 54,
              child: Icon(
                icon,
                color: isActive ? Colors.white : AppColors.inkBlack,
                size: 22,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: AppTypography.body(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppColors.inkBlack,
          ),
        ),
      ],
    );
  }
}
