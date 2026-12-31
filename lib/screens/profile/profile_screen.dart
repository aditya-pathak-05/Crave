import 'package:flutter/material.dart';

import '../../models/fulfillment_mode.dart';
import '../../models/placed_order.dart';
import '../../models/student.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/order_card.dart';
import '../auth/auth_screen.dart';
import '../shop/widgets/drop_spot_sheet.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.onBrowseMenu,
    required this.onOpenOrders,
    required this.onOpenCart,
  });

  final VoidCallback onBrowseMenu;
  final VoidCallback onOpenOrders;
  final VoidCallback onOpenCart;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notifications = true;
  bool _offers = false;

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _openAuth() {
    Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute<bool>(builder: (_) => const AuthScreen()));
  }

  Future<void> _editProfile(AppState state, Student student) async {
    final updated = await showDialog<Student>(
      context: context,
      builder: (_) => _EditProfileDialog(student: student),
    );
    if (updated == null || !mounted) return;
    state.signIn(updated);
    _message('Profile updated');
  }

  void _pickDropSpot(AppState state) {
    final outlets = state.catalogue.getOutlets();
    DropSpotSheet.show(
      context,
      mode: FulfillmentMode.drop,
      activeOutlet: outlets.first,
      outlets: outlets,
      selectedDropSpot: state.dropSpot,
      onSelectDropSpot: state.setDropSpot,
      onSelectOutlet: (_) {},
    );
  }

  void _showHelp() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help & support'),
        content: const SingleChildScrollView(
          child: Text(
            'Where is my order?\n'
            'Open the Orders tab to follow its progress.\n\n'
            'Can I order from more than one outlet?\n'
            'Yes. Items from all three outlets share one cart.\n\n'
            'Something wrong with an order?\n'
            'Show your order code at the outlet counter.',
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final student = state.student;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 35),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'MY ACCOUNT',
                style: textTheme.labelSmall?.copyWith(letterSpacing: 1.5),
              ),
              const SizedBox(height: 6),
              Text(
                'Your profile',
                style: textTheme.headlineMedium?.copyWith(fontSize: 26),
              ),
              const SizedBox(height: 18),
              _ProfileCard(
                student: student,
                orders: state.orders,
                onEdit: student == null
                    ? null
                    : () => _editProfile(state, student),
                onSignIn: _openAuth,
              ),
              const SizedBox(height: 20),
              _PerksCard(onBrowseMenu: widget.onBrowseMenu),
              const SizedBox(height: 28),
              const _SectionHeading(
                title: 'Your orders',
                subtitle: 'A little history of your cravings',
              ),
              if (state.orders.isEmpty)
                _SettingTile(
                  icon: Icons.receipt_long_outlined,
                  title: 'No orders yet',
                  subtitle: 'Your orders will show up here',
                  onTap: widget.onBrowseMenu,
                )
              else ...<Widget>[
                for (final order in state.orders.take(3))
                  OrderCard(
                    order: order,
                    onReorder: () {
                      state.reorder(order);
                      widget.onOpenCart();
                    },
                  ),
                TextButton(
                  onPressed: widget.onOpenOrders,
                  child: const Text('View all orders'),
                ),
              ],
              const SizedBox(height: 26),
              const _SectionHeading(
                title: 'Drop spot',
                subtitle: 'Where should we deliver?',
              ),
              _SettingTile(
                icon: Icons.location_on_outlined,
                title: state.dropSpot.label,
                subtitle: state.dropSpot.subtitle ?? 'NSUT Campus',
                onTap: () => _pickDropSpot(state),
              ),
              const SizedBox(height: 26),
              const _SectionHeading(
                title: 'Payments',
                subtitle: 'Your preferred payment method',
              ),
              for (final method in PaymentMethod.values)
                _SettingTile(
                  icon: method == PaymentMethod.upi
                      ? Icons.account_balance_wallet_outlined
                      : Icons.payments_outlined,
                  title: method.label,
                  subtitle: method.description,
                  trailing: Icon(
                    method == state.payment
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    size: 20,
                    color: method == state.payment
                        ? AppColors.primary
                        : AppColors.textFaint,
                  ),
                  onTap: () => state.setPayment(method),
                ),
              const SizedBox(height: 26),
              const _SectionHeading(
                title: 'Preferences',
                subtitle: 'Make CRAVE feel like yours',
              ),
              _SwitchTile(
                icon: Icons.notifications_none,
                title: 'Push notifications',
                subtitle: 'Updates about your orders',
                value: _notifications,
                onChanged: (value) => setState(() => _notifications = value),
              ),
              _SwitchTile(
                icon: Icons.mark_email_unread_outlined,
                title: 'Offers & updates',
                subtitle: 'Deals and new menu alerts',
                value: _offers,
                onChanged: (value) => setState(() => _offers = value),
              ),
              _SettingTile(
                icon: Icons.help_outline,
                title: 'Help & support',
                subtitle: 'Answers to common questions',
                onTap: _showHelp,
              ),
              if (student != null) ...<Widget>[
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: () {
                      state.signOut();
                      _message('You have been logged out');
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.danger,
                    ),
                    child: const Text('Log out'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.student,
    required this.orders,
    required this.onEdit,
    required this.onSignIn,
  });

  final Student? student;
  final List<PlacedOrder> orders;
  final VoidCallback? onEdit;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final student = this.student;
    final itemCount = orders.fold(0, (sum, order) => sum + order.itemCount);
    final spent = orders.fold(0, (sum, order) => sum + order.total);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                height: 62,
                width: 62,
                decoration: const BoxDecoration(
                  color: AppColors.primaryTint,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: student == null
                    ? const Icon(
                        Icons.person_outline_rounded,
                        color: AppColors.primary,
                        size: 28,
                      )
                    : Text(
                        student.initials,
                        style: textTheme.headlineMedium?.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      student?.name ?? 'Guest',
                      style: textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      student?.email ?? 'Sign in with your NSUT email',
                      style: textTheme.bodySmall,
                    ),
                    if (student?.phone != null) ...<Widget>[
                      const SizedBox(height: 3),
                      Text('+91 ${student!.phone}', style: textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
              if (student == null)
                FilledButton(onPressed: onSignIn, child: const Text('Sign in'))
              else
                IconButton(
                  onPressed: onEdit,
                  tooltip: 'Edit profile',
                  icon: const Icon(Icons.edit_outlined),
                  color: AppColors.primary,
                ),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              _ProfileStat(
                value: '${orders.length}',
                label: 'Orders',
                icon: Icons.receipt_long_outlined,
              ),
              _ProfileStat(
                value: '$itemCount',
                label: 'Items',
                icon: Icons.fastfood_outlined,
              ),
              _ProfileStat(
                value: '₹$spent',
                label: 'Spent',
                icon: Icons.savings_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PerksCard extends StatelessWidget {
  const _PerksCard({required this.onBrowseMenu});

  final VoidCallback onBrowseMenu;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[AppColors.promoDarkStart, AppColors.promoDarkEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'Good food. Free drop.',
            style: TextStyle(
              color: AppColors.canvas,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Orders of ₹${AppState.freeDropThreshold} or more are dropped anywhere on campus for free.',
            style: TextStyle(color: Colors.white70, height: 1.4),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onBrowseMenu,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.canvas,
              foregroundColor: AppColors.ink,
              minimumSize: const Size(0, 40),
            ),
            child: const Text('Order Now'),
          ),
        ],
      ),
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({required this.student});

  final Student student;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: widget.student.name,
  );
  late final TextEditingController _phone = TextEditingController(
    text: widget.student.phone,
  );

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final phone = _phone.text.trim();
    Navigator.of(context).pop(
      Student(
        name: _name.text.trim(),
        email: widget.student.email,
        phone: phone.isEmpty ? null : phone,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit profile'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Full name'),
              validator: (value) => (value ?? '').trim().length < 2
                  ? 'Enter your full name'
                  : null,
            ),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone'),
              validator: (value) {
                final phone = (value ?? '').trim();
                return phone.isEmpty || RegExp(r'^\d{10}$').hasMatch(phone)
                    ? null
                    : 'Enter a valid 10-digit phone number';
              },
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save changes')),
      ],
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: <Widget>[
        Icon(icon, size: 19, color: AppColors.primary),
        const SizedBox(height: 5),
        Text(value, style: textTheme.titleLarge),
        Text(label, style: textTheme.bodySmall?.copyWith(fontSize: 11)),
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: textTheme.headlineMedium),
          const SizedBox(height: 3),
          Text(subtitle, style: textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _TileCard extends StatelessWidget {
  const _TileCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      color: AppColors.canvas,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.hairline),
      ),
      child: child,
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return _TileCard(
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title, style: textTheme.titleMedium),
        subtitle: Text(subtitle, style: textTheme.bodySmall),
        trailing: trailing ?? const Icon(Icons.chevron_right, size: 20),
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return _TileCard(
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        secondary: Icon(icon, color: AppColors.primary),
        title: Text(title, style: textTheme.titleMedium),
        subtitle: Text(subtitle, style: textTheme.bodySmall),
      ),
    );
  }
}
