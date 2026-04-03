import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:tarea4/data/database/services_db.dart';
import 'package:tarea4/data/models/order.dart'; 

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  int _selectedTab = 0; 
  
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  String _selectedFilter = 'Todos'; 

  // NUEVO: Extraemos el Future a una variable para poder refrescarlo a voluntad
  late Future<List<OrderDAO>> _ordersFuture;

  @override
  void initState() {
    super.initState();
    _refreshOrders();
  }

  // NUEVO: Método para recargar la base de datos y la UI
  void _refreshOrders() {
    setState(() {
      _ordersFuture = ServicesDB().SELECT(tblName: 'Orders', factory: OrderDAO.fromMap);
    });
  }

  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  Map<DateTime, List<OrderDAO>> _groupOrders(List<OrderDAO> orders) {
    Map<DateTime, List<OrderDAO>> data = {};
    for (var order in orders) {
      if (order.deliveryDate != null) {
        DateTime date = _normalizeDate(DateTime.parse(order.deliveryDate!));
        if (data[date] == null) data[date] = [];
        data[date]!.add(order);
      }
    }
    return data;
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'por cumplir':
        return Colors.green;
      case 'cancelado':
        return Colors.red;
      case 'completado':
        return Colors.white;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200.0,
            floating: false,
            pinned: true,
            flexibleSpace: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  "https://blog.planview.com/wp-content/uploads/2022/05/iStock-1293656833-1024x585.jpg", 
                  fit: BoxFit.cover,
                ),
                Container(color: Colors.black.withOpacity(0.6)),
                const SafeArea(
                  child: Center(
                    child: Text(
                      "Orders",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SliverPersistentHeader(
            pinned: true,
            delegate: _ViewHeaderDelegate(
              selectedTab: _selectedTab,
              onTabChanged: (index) {
                setState(() {
                  _selectedTab = index;
                });
              },
            ),
          ),

          SliverFillRemaining(
            child: FutureBuilder<List<OrderDAO>>(
              future: _ordersFuture, // USAMOS EL FUTURE VARIABLE AQUI
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: colorScheme.primary));
                }
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("No hay ventas o servicios registrados."));
                }

                final allOrders = snapshot.data!;
                final groupedOrders = _groupOrders(allOrders);

                return _selectedTab == 0
                    ? _buildCalendarView(groupedOrders, colorScheme)
                    : _buildListView(allOrders, colorScheme);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarView(Map<DateTime, List<OrderDAO>> groupedOrders, ColorScheme colorScheme) {
    return Column(
      children: [
        TableCalendar<OrderDAO>(
          firstDay: DateTime.utc(2020, 1, 1),
          lastDay: DateTime.utc(2030, 12, 31),
          focusedDay: _focusedDay,
          selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              _selectedDay = selectedDay;
              _focusedDay = focusedDay;
            });

            final eventsOnDay = groupedOrders[_normalizeDate(selectedDay)] ?? [];
            if (eventsOnDay.isNotEmpty) {
              _showDayEventsModal(context, selectedDay, eventsOnDay, colorScheme);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("No hay eventos para este día")),
              );
            }
          },
          eventLoader: (day) => groupedOrders[_normalizeDate(day)] ?? [],
          calendarStyle: CalendarStyle(
            todayDecoration: BoxDecoration(color: colorScheme.primary.withOpacity(0.5), shape: BoxShape.circle),
            selectedDecoration: BoxDecoration(color: colorScheme.primary, shape: BoxShape.circle),
          ),
          calendarBuilders: CalendarBuilders(
            markerBuilder: (context, date, events) {
              if (events.isEmpty) return const SizedBox();
              return Positioned(
                bottom: 1,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: events.take(4).map((event) { 
                    final color = _getStatusColor(event.status);
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1.0),
                      width: 8.0,
                      height: 8.0,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color,
                        border: Border.all(color: Colors.grey.shade400, width: 0.5), 
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showDayEventsModal(BuildContext context, DateTime date, List<OrderDAO> events, ColorScheme colorScheme) {
    showDialog(
      context: context,
      builder: (context) => Dialog.fullscreen(
        child: Scaffold(
          appBar: AppBar(
            title: Text("Eventos del ${date.day}/${date.month}/${date.year}"),
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              return _buildOrderCard(
                event, 
                colorScheme,
                onStatusChanged: () {
                  Navigator.pop(context); // Cierra el modal automáticamente
                  _refreshOrders(); // Actualiza el calendario de fondo
                }
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildListView(List<OrderDAO> allOrders, ColorScheme colorScheme) {
    List<OrderDAO> filteredOrders = allOrders;
    if (_selectedFilter != 'Todos') {
      filteredOrders = allOrders.where((o) => o.status?.toLowerCase() == _selectedFilter.toLowerCase()).toList();
    }

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          // FIX: Nombres idénticos a los guardados en la BD
          child: Row(
            children: ['Todos', 'Por cumplir', 'Completado', 'Cancelado'].map((filter) {
              final isSelected = _selectedFilter == filter;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: FilterChip(
                  label: Text(filter),
                  selected: isSelected,
                  selectedColor: colorScheme.primary.withOpacity(0.2),
                  checkmarkColor: colorScheme.primary,
                  onSelected: (bool selected) {
                    setState(() {
                      _selectedFilter = filter;
                    });
                  },
                ),
              );
            }).toList(),
          ),
        ),
        
        Expanded(
          child: filteredOrders.isEmpty
              ? const Center(child: Text("No hay registros con este estatus."))
              : ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: filteredOrders.length,
                  itemBuilder: (context, index) {
                    return _buildOrderCard(
                      filteredOrders[index], 
                      colorScheme,
                      // Actualiza la lista directamente
                      onStatusChanged: _refreshOrders 
                    );
                  },
                ),
        ),
      ],
    );
  }

  // AÑADIDO: Recibe un callback 'onStatusChanged' para saber cuándo refrescar la pantalla
  Widget _buildOrderCard(OrderDAO order, ColorScheme colorScheme, {required VoidCallback onStatusChanged}) {
    final statusColor = _getStatusColor(order.status);
    
    IconData statusIcon = Icons.help_outline;
    if (order.status?.toLowerCase() == 'por cumplir') {
      statusIcon = Icons.hourglass_top;
    } else if (order.status?.toLowerCase() == 'completado') {
      statusIcon = Icons.check_circle;
    } else if (order.status?.toLowerCase() == 'cancelado') {
      statusIcon = Icons.cancel;
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: statusColor, width: 1.5),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: statusColor.withOpacity(0.2),
          child: Icon(statusIcon, color: statusColor),
        ),
        title: Text("Order #${order.no ?? 'S/N'}", style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Client ID: ${order.idClient ?? 'Unknown'}"),
            Text("Delivery: ${order.deliveryDate ?? 'No date'}"),
          ],
        ),
        // NUEVO: El trailing ahora es un menú desplegable para cambiar el estatus
        trailing: PopupMenuButton<String>(
          tooltip: "Cambiar Estatus",
          initialValue: order.status,
          onSelected: (String newStatus) async {
            if (newStatus == order.status) return; // Si elige el mismo, no hacemos nada
            
            // Actualizamos la base de datos
            await ServicesDB().UPDATE(
              data: {'status': newStatus}, 
              id: order.no!, // Pasamos el ID de la orden
              tblName: 'Orders', 
              column: 'no' // IMPORTANTE: Indicamos que la llave primaria de Orders se llama 'no'
            );
            
            // Llamamos al callback para refrescar la vista
            onStatusChanged();
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
            const PopupMenuItem<String>(value: 'Por cumplir', child: Text('Por cumplir')),
            const PopupMenuItem<String>(value: 'Completado', child: Text('Completado')),
            const PopupMenuItem<String>(value: 'Cancelado', child: Text('Cancelado')),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  order.status?.toUpperCase() ?? 'DESCONOCIDO',
                  style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 10),
                ),
                const SizedBox(width: 4),
                Icon(Icons.arrow_drop_down, color: statusColor, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ViewHeaderDelegate extends SliverPersistentHeaderDelegate {
  final int selectedTab;
  final Function(int) onTabChanged;

  _ViewHeaderDelegate({required this.selectedTab, required this.onTabChanged});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Builder(
      builder: (innerContext) {
        final theme = Theme.of(innerContext);
        final colorScheme = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;

        return Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            border: Border(bottom: BorderSide(color: theme.dividerColor.withOpacity(0.05), width: 1)),
          ),
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            children: [
              _buildPill("Calendar", 0, colorScheme, isDark),
              _buildPill("List", 1, colorScheme, isDark),
            ],
          ),
        );
      }
    );
  }

  Widget _buildPill(String title, int index, ColorScheme colorScheme, bool isDark) {
    final isSelected = selectedTab == index;
    return GestureDetector(
      onTap: () => onTabChanged(index),
      child: Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: isSelected ? colorScheme.primary : (isDark ? Colors.grey[800] : Colors.grey[300]),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface, 
            ),
          ),
        ),
      ),
    );
  }

  @override
  double get maxExtent => 60.0;
  @override
  double get minExtent => 60.0;
  @override
  bool shouldRebuild(covariant _ViewHeaderDelegate oldDelegate) => oldDelegate.selectedTab != selectedTab;
}