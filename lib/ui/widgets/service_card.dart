import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tarea4/providers/cart.dart';
import 'package:tarea4/data/models/service.dart'; 

class ServiceCard extends StatelessWidget {
  final ServiceDAO service;
  const ServiceCard({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context, listen: false);
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 4,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(child: Icon(Icons.settings, size: 50, color: colorScheme.onSurfaceVariant)), 
          
          Text(
            service.name ?? "Service", 
            style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.onSurface),
            textAlign: TextAlign.center,
          ),
          Text(
            "\$${service.unPrice?.toStringAsFixed(2) ?? '0.00'}",
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
          
          ElevatedButton(
            onPressed: () {
              int quantity = 1;

              showDialog(
                context: context,
                builder: (ctx) => StatefulBuilder(
                  builder: (context, setDialogState) {
                    return AlertDialog(
                      backgroundColor: colorScheme.surface,
                      title: Text(service.name ?? "Service", style: TextStyle(color: colorScheme.onSurface)),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text("Select quantity", style: TextStyle(color: colorScheme.onSurfaceVariant)),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                color: colorScheme.primary,
                                iconSize: 32,
                                onPressed: () {
                                  if (quantity > 1) setDialogState(() => quantity--);
                                },
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                child: Text(
                                  '$quantity',
                                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: colorScheme.onSurface),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                color: colorScheme.primary,
                                iconSize: 32,
                                onPressed: () => setDialogState(() => quantity++),
                              ),
                            ],
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("Cancel"),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorScheme.primary,
                            foregroundColor: colorScheme.onPrimary,
                          ),
                          onPressed: () {
                            cart.addItem(service, quantity);
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("${service.name} added to cart"),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                          child: const Text("Add to Cart"),
                        ),
                      ],
                    );
                  },
                ),
              );
            },
            child: const Text("Add to Cart"),
          ),
        ],
      ),
    );
  }
}