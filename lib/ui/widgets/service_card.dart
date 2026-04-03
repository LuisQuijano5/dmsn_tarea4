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

    return Card(
      elevation: 4,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Expanded(child: Icon(Icons.settings, size: 50)), 
          
          Text(
            service.name ?? "Service", 
            style: const TextStyle(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          Text("\$${service.unPrice?.toStringAsFixed(2) ?? '0.00'}"),
          
          ElevatedButton(
            onPressed: () {
              cart.addItem(service); 
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("${service.name} was added"), 
                  duration: const Duration(seconds: 1),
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