import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:tarea4/providers/cart.dart'; 
import 'package:tarea4/data/database/services_db.dart';
import 'package:tarea4/data/models/clients.dart';
import 'package:tarea4/data/models/order.dart';
import 'package:tarea4/services/notifications.dart';

class CartCheckoutModal extends StatefulWidget {
  const CartCheckoutModal({super.key});

  @override
  State<CartCheckoutModal> createState() => _CartCheckoutModalState();
}

class _CartCheckoutModalState extends State<CartCheckoutModal> {
  int? _selectedClientId;
  DateTime? _selectedDate;
  bool _notifyUser = false;

  Future<void> _pickDeliveryDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)), 
      firstDate: DateTime.now(), 
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final cart = context.watch<CartProvider>();

    return Container(
      height: MediaQuery.of(context).size.height * 0.85, 
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colorScheme.primary.withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Checkout", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: colorScheme.primary)),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
          ),

          if (cart.items.isEmpty)
            Expanded(child: Center(child: Text("Your cart is empty", style: TextStyle(color: colorScheme.onSurface)))),

          if (cart.items.isNotEmpty) ...[
            Expanded(
              child: ListView.builder(
                itemCount: cart.items.length,
                itemBuilder: (context, index) {
                  final item = cart.items[index];
                  return ListTile(
                    leading: const Icon(Icons.build_circle, color: Colors.grey),
                    title: Text(item.service.name ?? "Service", style: TextStyle(color: colorScheme.onSurface)),
                    subtitle: Text("\$${item.service.unPrice?.toStringAsFixed(2) ?? '0.00'}", style: TextStyle(color: colorScheme.onSurfaceVariant)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () => cart.updateQuantity(item.service, item.quantity - 1),
                        ),
                        Text('${item.quantity}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: colorScheme.onSurface)),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () => cart.updateQuantity(item.service, item.quantity + 1),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => cart.removeItem(item.service),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            const Divider(),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                children: [
                  FutureBuilder<List<ClientDAO>>(
                    future: ServicesDB().SELECT(tblName: 'Clients', factory: ClientDAO.fromMap),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const LinearProgressIndicator();
                      
                      return DropdownButtonFormField<int>(
                        dropdownColor: colorScheme.surface,
                        style: TextStyle(color: colorScheme.onSurface), 
                        decoration: const InputDecoration(
                          labelText: "Select Client",
                          border: OutlineInputBorder(),
                        ),
                        value: _selectedClientId,
                        items: snapshot.data!.map((client) {
                          return DropdownMenuItem<int>(
                            value: client.id, 
                            child: Text(
                              "${client.name} ${client.lastName ?? client.lastName}",
                              style: TextStyle(color: colorScheme.onSurface),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) => setState(() => _selectedClientId = val),
                      );
                    },
                  ),
                  const SizedBox(height: 15),

                  ListTile(
                    shape: RoundedRectangleBorder(
                      side: BorderSide(color: theme.dividerColor),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    leading: Icon(Icons.calendar_month, color: colorScheme.primary),
                    title: Text(
                      _selectedDate == null 
                        ? "Delivery Date" 
                        : "${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}",
                      style: TextStyle(color: colorScheme.onSurface),
                    ),
                    trailing: const Icon(Icons.edit),
                    onTap: () => _pickDeliveryDate(context),
                  ),
                  const SizedBox(height: 5),

                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text("Notify user", style: TextStyle(color: colorScheme.onSurface)),
                    value: _notifyUser,
                    activeColor: colorScheme.primary,
                    onChanged: (val) => setState(() => _notifyUser = val),
                  ),
                  
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Total:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colorScheme.onSurface)),
                      Text(
                        "\$${cart.totalAmount.toStringAsFixed(2)}", 
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colorScheme.primary)
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20, top: 10),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: _selectedClientId == null || _selectedDate == null
                    ? null 
                    : () => _procesarOrden(context, cart),
                child: const Text("Confirm Order", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ]
        ],
      ),
    );
  }

  Future<void> _procesarOrden(BuildContext context, CartProvider cart) async {
    showDialog(
      context: context, 
      barrierDismissible: false, 
      builder: (_) => const Center(child: CircularProgressIndicator())
    );

    try {
      final String employeeEmail = FirebaseAuth.instance.currentUser?.email ?? 'Unknown';

      Map<String, dynamic> nuevaOrden = {
        'id_client': _selectedClientId,
        'status': 'Pending',
        'order_date': DateTime.now().toIso8601String(),
        'delivery_date': _selectedDate!.toIso8601String(),
        'notify': _notifyUser ? 1 : 0, 
        'employee_email': employeeEmail,
        'total': cart.totalAmount,
      };

      int idOrdenInsertada = await ServicesDB().INSERT(nuevaOrden, 'Orders');

      for (var item in cart.items) {
        Map<String, dynamic> detalle = {
          'id_client': _selectedClientId,
          'no_order': idOrdenInsertada, 
          'id_service': item.service.id,
          'quantity': item.quantity, 
        };
        await ServicesDB().INSERT(detalle, 'Order_Details');
      }

      if (_notifyUser) {
        await NotificationService.showOrderNotification(idOrdenInsertada, 'Pending');
        await NotificationService.scheduleReminder(idOrdenInsertada, _selectedDate!);
      }

      if (context.mounted) {
        Navigator.pop(context); 
        cart.clearCart(); 
        Navigator.pop(context);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Order created successfully!"), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); 
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error creating order: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }
}