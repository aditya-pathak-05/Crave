import 'package:flutter/material.dart';

void main() => runApp(const CraveApp());

const orange = Color(0xFFFF6B35);
const ink = Color(0xFF252525);
const muted = Color(0xFF777777);

class CraveApp extends StatefulWidget {
  const CraveApp({super.key});

  @override
  State<CraveApp> createState() => _CraveAppState();
}

class _CraveAppState extends State<CraveApp> {
  bool darkMode = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CRAVE',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F7F7),
        colorScheme: ColorScheme.fromSeed(
          seedColor: orange,
          brightness: Brightness.light,
        ),
        fontFamily: 'Roboto',
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: orange,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
      home: ProfilePage(
        darkMode: darkMode,
        onDarkModeChanged: (value) {
          setState(() => darkMode = value);
        },
      ),
    );
  }
}

class ProfilePage extends StatefulWidget {
  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged;

  const ProfilePage({
    super.key,
    required this.darkMode,
    required this.onDarkModeChanged,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool notifications = true;
  bool offers = false;

  final List<Map<String, String>> orders = [
    {
      'restaurant': 'La Pino\'z Pizza',
      'item': 'Farmhouse Pizza + Garlic Bread',
      'price': '₹449',
      'date': 'Today, 1:20 PM',
      'status': 'Delivered',
      'icon': '🍕',
    },
    {
      'restaurant': 'Burger Singh',
      'item': 'Crispy Veg Burger + Fries',
      'price': '₹229',
      'date': '24 Dec 2026, 8:15 PM',
      'status': 'Delivered',
      'icon': '🍔',
    },
    {
      'restaurant': 'Wow! Momo',
      'item': 'Veg Steamed Momos',
      'price': '₹179',
      'date': '21 Dec 2026, 7:40 PM',
      'status': 'Delivered',
      'icon': '🥟',
    },
  ];

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
        backgroundColor: ink,
      ),
    );
  }

  void editProfile() {
    final nameController = TextEditingController(text: 'Abhinav Jain');
    final emailController = TextEditingController(
      text: 'abhinav.jain@email.com',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Full name'),
            ),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: orange),
            onPressed: () {
              Navigator.pop(context);
              message('Profile updated successfully!');
            },
            child: const Text('Save changes'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: const Text(
          'CRAVE',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            color: orange,
            fontSize: 23,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => message('Help centre coming soon!'),
            icon: const Icon(Icons.headset_mic_outlined),
            tooltip: 'Help',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 35),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MY ACCOUNT',
                  style: TextStyle(
                    color: muted,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your profile',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 18),

                // Profile card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF292929) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark ? Colors.white10 : Colors.black12,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            height: 66,
                            width: 66,
                            decoration: BoxDecoration(
                              color: orange.withOpacity(.13),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              'AJ',
                              style: TextStyle(
                                color: orange,
                                fontSize: 23,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 15),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Abhinav Jain',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(height: 5),
                                Text(
                                  'abhinav.jain@email.com',
                                  style: TextStyle(color: muted),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  '+91 ••••• ••210',
                                  style: TextStyle(color: muted),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: editProfile,
                            icon: const Icon(Icons.edit_outlined),
                            color: orange,
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Divider(),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          const ProfileStat(
                            value: '12',
                            label: 'Orders',
                            icon: Icons.receipt_long_outlined,
                          ),
                          Container(
                            height: 35,
                            width: 1,
                            color: Colors.grey.withOpacity(.3),
                          ),
                          const ProfileStat(
                            value: '₹320',
                            label: 'Saved',
                            icon: Icons.savings_outlined,
                          ),
                          Container(
                            height: 35,
                            width: 1,
                            color: Colors.grey.withOpacity(.3),
                          ),
                          const ProfileStat(
                            value: '4.8',
                            label: 'Rating',
                            icon: Icons.star_outline,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Membership card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF292929), Color(0xFF494039)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.workspace_premium,
                            color: Color(0xFFFFC46B),
                            size: 27,
                          ),
                          const SizedBox(width: 9),
                          const Text(
                            'CRAVE PLUS',
                            style: TextStyle(
                              color: Color(0xFFFFC46B),
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.4,
                            ),
                          ),
                          const Spacer(),
                          const Text(
                            'MEMBER',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Good food. Better perks.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 7),
                      const Text(
                        'Enjoy exclusive deals, member-only offers '
                        'and special discounts on selected orders.',
                        style: TextStyle(color: Colors.white70, height: 1.4),
                      ),
                      const SizedBox(height: 17),
                      OutlinedButton(
                        onPressed: () =>
                            message('Membership details coming soon!'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFFFC46B),
                          side: const BorderSide(color: Color(0xFFFFC46B)),
                        ),
                        child: const Text('Explore benefits'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // Orders
                const SectionHeading(
                  title: 'Your orders',
                  subtitle: 'A little history of your cravings',
                ),
                const SizedBox(height: 13),
                ...orders.map(
                  (order) => OrderCard(
                    order: order,
                    onReorder: () => message(
                      'Added ${order['restaurant']} to your reorder list!',
                    ),
                    onTrack: () => message('Your order was delivered.'),
                  ),
                ),

                const SizedBox(height: 26),

                // Offers
                const SectionHeading(
                  title: 'Offers & rewards',
                  subtitle: 'Deals worth checking out',
                ),
                const SizedBox(height: 13),
                SettingTile(
                  icon: Icons.local_offer_outlined,
                  title: 'Available coupons',
                  subtitle: 'Explore deals on your next order',
                  trailing: const Text(
                    '3 NEW',
                    style: TextStyle(
                      color: orange,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                  onTap: () => message('Opening available coupons...'),
                ),
                SettingTile(
                  icon: Icons.card_giftcard_outlined,
                  title: 'Refer & earn',
                  subtitle: 'Invite friends and unlock rewards',
                  onTap: () => message('Referral feature coming soon!'),
                ),

                const SizedBox(height: 26),

                // Address
                const SectionHeading(
                  title: 'Saved addresses',
                  subtitle: 'Where should we deliver?',
                ),
                const SizedBox(height: 13),
                SettingTile(
                  icon: Icons.home_outlined,
                  title: 'Home',
                  subtitle: 'Dwarka, New Delhi',
                  trailing: const Icon(Icons.more_horiz),
                  onTap: () => message('Home address selected'),
                ),
                SettingTile(
                  icon: Icons.school_outlined,
                  title: 'College',
                  subtitle: 'NSUT, Dwarka, New Delhi',
                  trailing: const Icon(Icons.more_horiz),
                  onTap: () => message('College address selected'),
                ),
                TextButton.icon(
                  onPressed: () => message('Add address feature coming soon!'),
                  icon: const Icon(Icons.add, color: orange),
                  label: const Text(
                    'Add a new address',
                    style: TextStyle(color: orange),
                  ),
                ),

                const SizedBox(height: 25),

                // Payment
                const SectionHeading(
                  title: 'Payments',
                  subtitle: 'Your preferred payment methods',
                ),
                const SizedBox(height: 13),
                SettingTile(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'UPI',
                  subtitle: 'Manage your payment options',
                  onTap: () => message('Payment settings coming soon!'),
                ),
                SettingTile(
                  icon: Icons.credit_card_outlined,
                  title: 'Cards & saved methods',
                  subtitle: 'Manage cards and other methods',
                  onTap: () => message('Saved payment methods coming soon!'),
                ),

                const SizedBox(height: 25),

                // Settings
                const SectionHeading(
                  title: 'Preferences',
                  subtitle: 'Make CRAVE feel like yours',
                ),
                const SizedBox(height: 13),
                SwitchTile(
                  icon: Icons.notifications_none,
                  title: 'Push notifications',
                  subtitle: 'Updates about your orders',
                  value: notifications,
                  onChanged: (v) => setState(() => notifications = v),
                ),
                SwitchTile(
                  icon: Icons.mark_email_unread_outlined,
                  title: 'Offers & updates',
                  subtitle: 'Get deals and new restaurant alerts',
                  value: offers,
                  onChanged: (v) => setState(() => offers = v),
                ),
                SwitchTile(
                  icon: Icons.dark_mode_outlined,
                  title: 'Dark mode',
                  subtitle: 'Switch your app appearance',
                  value: widget.darkMode,
                  onChanged: widget.onDarkModeChanged,
                ),
                SettingTile(
                  icon: Icons.help_outline,
                  title: 'Help & support',
                  subtitle: 'FAQs, complaints and assistance',
                  onTap: () => message('Help centre coming soon!'),
                ),
                SettingTile(
                  icon: Icons.star_outline,
                  title: 'Rate CRAVE',
                  subtitle: 'Tell us how we are doing',
                  onTap: () => message('Thanks for supporting CRAVE!'),
                ),

                const SizedBox(height: 24),
                Center(
                  child: Column(
                    children: [
                      TextButton(
                        onPressed: () => message('You have been logged out.'),
                        child: const Text(
                          'Log out',
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'CRAVE v1.0.0 • Made for food lovers',
                        style: TextStyle(color: muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: width < 650
          ? NavigationBar(
              selectedIndex: 3,
              onDestinationSelected: (index) {
                if (index != 3) {
                  message('This demo focuses on the Profile page.');
                }
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.search),
                  label: 'Search',
                ),
                NavigationDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  label: 'Orders',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  label: 'Profile',
                ),
              ],
            )
          : null,
    );
  }
}

class ProfileStat extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;

  const ProfileStat({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 19, color: orange),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        Text(label, style: const TextStyle(color: muted, fontSize: 11)),
      ],
    );
  }
}

class SectionHeading extends StatelessWidget {
  final String title;
  final String subtitle;

  const SectionHeading({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 3),
        Text(subtitle, style: const TextStyle(color: muted, fontSize: 12)),
      ],
    );
  }
}

class OrderCard extends StatelessWidget {
  final Map<String, String> order;
  final VoidCallback onReorder;
  final VoidCallback onTrack;

  const OrderCard({
    super.key,
    required this.order,
    required this.onReorder,
    required this.onTrack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(.15)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 48,
                width: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: orange.withOpacity(.10),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Text(
                  order['icon']!,
                  style: const TextStyle(fontSize: 25),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order['restaurant']!,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order['item']!,
                      style: const TextStyle(color: muted, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order['date']!,
                      style: const TextStyle(color: muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Text(
                order['price']!,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 15),
              const SizedBox(width: 5),
              Text(
                order['status']!,
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: onTrack,
                child: const Text(
                  'Details',
                  style: TextStyle(color: muted, fontSize: 12),
                ),
              ),
              OutlinedButton(
                onPressed: onReorder,
                style: OutlinedButton.styleFrom(
                  foregroundColor: orange,
                  side: const BorderSide(color: orange),
                  padding: const EdgeInsets.symmetric(horizontal: 13),
                  minimumSize: const Size(0, 34),
                ),
                child: const Text('Reorder', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  const SettingTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      color: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.withOpacity(.13)),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 3),
        leading: Icon(icon, color: orange),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: muted, fontSize: 11),
        ),
        trailing: trailing ?? const Icon(Icons.chevron_right, size: 20),
      ),
    );
  }
}

class SwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const SwitchTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      color: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.withOpacity(.13)),
      ),
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        activeColor: orange,
        secondary: Icon(icon, color: orange),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: muted, fontSize: 11),
        ),
      ),
    );
  }
}
