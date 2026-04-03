import 'package:flutter/material.dart';
import 'package:tarea4/providers/cart.dart';
import 'package:provider/provider.dart';
import 'package:badges/badges.dart' as badges;
import 'package:tarea4/ui/widgets/cart_modal.dart';

class CartBadge extends StatelessWidget {
  const CartBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        return badges.Badge(
          position: badges.BadgePosition.topEnd(top: -10, end: -12),
          showBadge: cart.itemCount > 0,
          badgeContent: Text(
            '${cart.itemCount}',
            style: const TextStyle(color: Colors.white, fontSize: 10),
          ),
          child: IconButton(
            icon: const Icon(Icons.shopping_cart),
            color: Colors.white,
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true, 
              backgroundColor: Colors.transparent, 
              builder: (context) => const CartCheckoutModal(),
            ),
          ),
        );
      },
    );
  }
}