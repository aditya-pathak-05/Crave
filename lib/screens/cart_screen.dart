import 'package:flutter/material.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  // Campus Safal colour palette
  static const Color green = Color(0xFF168447);
  static const Color navy = Color(0xFF101827);
  static const Color background = Color(0xFFF5F7F8);

  static const int freeDeliveryLimit = 150;
  static const int deliveryFee = 20;

  final List<CartItem> cartItems = [
    CartItem(
      name: 'Amul Kool Kesar',
      description: '180 ml',
      price: 25,
      emoji: '🥛',
      quantity: 1,
    ),
    CartItem(
      name: 'Cold Coffee',
      description: 'Freshly Made',
      price: 50,
      emoji: '☕',
      quantity: 1,
    ),
    CartItem(
      name: 'Maggi Noodles',
      description: '70 g',
      price: 14,
      emoji: '🍜',
      quantity: 1,
    ),
  ];

  int get subtotal {
    return cartItems.fold(
      0,
      (sum, item) => sum + item.price * item.quantity,
    );
  }

  int get currentDeliveryFee {
    return subtotal >= freeDeliveryLimit ? 0 : deliveryFee;
  }

  int get total => subtotal + currentDeliveryFee;

  int get remainingAmount {
    return (freeDeliveryLimit - subtotal)
        .clamp(0, freeDeliveryLimit)
        .toInt();
  }

  void increaseQuantity(CartItem item) {
    setState(() {
      item.quantity++;
    });
  }

  void decreaseQuantity(CartItem item) {
    setState(() {
      if (item.quantity > 1) {
        item.quantity--;
      } else {
        cartItems.remove(item);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back,
            color: navy,
          ),
        ),
        title: const Text(
          'My Cart',
          style: TextStyle(
            color: navy,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
      ),

      body: cartItems.isEmpty
          ? emptyCart()
          : LayoutBuilder(
              builder: (context, constraints) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 850),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          deliveryLocation(),

                          const SizedBox(height: 22),

                          freeDeliveryBanner(),

                          const SizedBox(height: 25),

                          const Text(
                            'Your Items',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: navy,
                            ),
                          ),

                          const SizedBox(height: 13),

                          ...cartItems.map((item) => itemCard(item)),

                          const SizedBox(height: 12),

                          addMoreButton(),

                          const SizedBox(height: 25),

                          const Text(
                            'Bill Details',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: navy,
                            ),
                          ),

                          const SizedBox(height: 13),

                          billDetails(),

                          const SizedBox(height: 22),

                          checkoutButton(),

                          const SizedBox(height: 25),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  // Delivery location section
  Widget deliveryLocation() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE8ECEE)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.location_on_outlined,
            color: green,
            size: 27,
          ),
          const SizedBox(width: 12),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Delivering to',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'NSUT Campus, Dwarka',
                  style: TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          const Icon(
            Icons.keyboard_arrow_down,
            color: navy,
          ),
        ],
      ),
    );
  }

  // Free delivery progress
  Widget freeDeliveryBanner() {
    double progress =
        (subtotal / freeDeliveryLimit).clamp(0.0, 1.0).toDouble();

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            remainingAmount == 0
                ? 'You unlocked FREE delivery!'
                : 'Add ₹$remainingAmount more for FREE delivery',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 12),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(green),
            ),
          ),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '₹$subtotal / ₹$freeDeliveryLimit',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
              const Icon(
                Icons.local_shipping_outlined,
                color: Colors.white,
                size: 21,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Individual cart item
  Widget itemCard(CartItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE8ECEE)),
      ),
      child: Row(
        children: [
          Container(
            height: 76,
            width: 76,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Text(
              item.emoji,
              style: const TextStyle(fontSize: 37),
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  item.description,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 9),

                Text(
                  '₹${item.price}',
                  style: const TextStyle(
                    color: navy,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          Container(
            height: 35,
            decoration: BoxDecoration(
              color: green,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                quantityButton(
                  Icons.remove,
                  () => decreaseQuantity(item),
                ),

                Text(
                  '${item.quantity}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                quantityButton(
                  Icons.add,
                  () => increaseQuantity(item),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget quantityButton(IconData icon, VoidCallback onTap) {
    return IconButton(
      onPressed: onTap,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(
        minWidth: 30,
        minHeight: 32,
      ),
      icon: Icon(
        icon,
        color: Colors.white,
        size: 17,
      ),
    );
  }

  // Add more items
  Widget addMoreButton() {
    return OutlinedButton.icon(
      onPressed: () => Navigator.pop(context),
      icon: const Icon(Icons.add, size: 19),
      label: const Text(
        'Add More Items',
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: green,
        side: const BorderSide(color: green),
        minimumSize: const Size(double.infinity, 46),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  // Bill details
  Widget billDetails() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE8ECEE)),
      ),
      child: Column(
        children: [
          billRow('Item Total', '₹$subtotal'),

          const SizedBox(height: 13),

          billRow(
            'Delivery Fee',
            currentDeliveryFee == 0
                ? 'FREE'
                : '₹$currentDeliveryFee',
            greenText: currentDeliveryFee == 0,
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1),
          ),

          billRow(
            'Grand Total',
            '₹$total',
            bold: true,
          ),
        ],
      ),
    );
  }

  Widget billRow(
    String title,
    String amount, {
    bool bold = false,
    bool greenText = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: navy,
            fontSize: 14,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),

        Text(
          amount,
          style: TextStyle(
            color: greenText ? green : navy,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // Checkout button
  Widget checkoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Checkout coming soon!'),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: green,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11),
          ),
        ),
        child: Text(
          'Proceed to Checkout  →  ₹$total',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // Empty cart screen
  Widget emptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.shopping_bag_outlined,
            size: 75,
            color: Colors.grey,
          ),

          const SizedBox(height: 15),

          const Text(
            'Your cart is empty!',
            style: TextStyle(
              color: navy,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Add something delicious to get started.',
            style: TextStyle(color: Colors.grey),
          ),

          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Explore Menu'),
          ),
        ],
      ),
    );
  }
}

class CartItem {
  String name;
  String description;
  int price;
  String emoji;
  int quantity;

  CartItem({
    required this.name,
    required this.description,
    required this.price,
    required this.emoji,
    required this.quantity,
  });
}
