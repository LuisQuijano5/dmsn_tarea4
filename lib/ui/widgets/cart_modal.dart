import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tarea4/providers/cart.dart'; 
import 'package:tarea4/data/database/services_db.dart';
import 'package:tarea4/data/models/clients.dart';
import 'package:tarea4/data/models/order.dart';
// import 'package:tarea4/data/models/order_details.dart';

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
            const Expanded(child: Center(child: Text("Tu carrito está vacío"))),

          if (cart.items.isNotEmpty) ...[
            Expanded(
              child: ListView.builder(
                itemCount: cart.items.length,
                itemBuilder: (context, index) {
                  final item = cart.items[index];
                  return ListTile(
                    leading: const Icon(Icons.build_circle, color: Colors.grey),
                    title: Text(item.name ?? "Servicio"),
                    subtitle: Text("\$${item.unPrice?.toStringAsFixed(2) ?? '0.00'}"),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () {
                        cart.removeItem(item); 
                      },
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
                        decoration: const InputDecoration(
                          labelText: "Seleccionar Cliente",
                          border: OutlineInputBorder(),
                        ),
                        value: _selectedClientId,
                        items: snapshot.data!.map((client) {
                          return DropdownMenuItem<int>(
                            value: client.id, 
                            child: Text("${client.name} ${client.lastName}"),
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
                    title: Text(_selectedDate == null 
                        ? "Fecha de entrega" 
                        : "${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}"),
                    trailing: const Icon(Icons.edit),
                    onTap: () => _pickDeliveryDate(context),
                  ),
                  const SizedBox(height: 5),

                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text("Notificar al usuario"),
                    value: _notifyUser,
                    activeColor: colorScheme.primary,
                    onChanged: (val) => setState(() => _notifyUser = val),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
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
                child: const Text("Confirmar Orden", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
      Map<String, dynamic> nuevaOrden = {
        'id_client': _selectedClientId,
        'status': 'Por cumplir',
        'order_date': DateTime.now().toIso8601String(),
        'delivery_date': _selectedDate!.toIso8601String(),
        'notify': _notifyUser ? 1 : 0, 
      };

      int idOrdenInsertada = await ServicesDB().INSERT(nuevaOrden, 'Orders');

      for (var item in cart.items) {
        Map<String, dynamic> detalle = {
          'id_client': _selectedClientId,
          'no_order': idOrdenInsertada, 
          'id_service': item.id,
          'quantity': 1, 
        };
        await ServicesDB().INSERT(detalle, 'Order_Details');
      }

      if (context.mounted) {
        Navigator.pop(context); 
        
        cart.clearCart(); 
        Navigator.pop(context);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("¡Orden generada con éxito!"), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); 
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error al crear la orden: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }
}