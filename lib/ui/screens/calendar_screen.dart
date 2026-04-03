import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:tarea4/data/database/services_db.dart';
import 'package:tarea4/data/models/order.dart';
import 'package:tarea4/services/notifications.dart'; 

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  int _selectedTab = 0; 
  
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  String _selectedFilter = 'All'; 

  late Future<List<OrderDAO>> _ordersFuture;

  @override
  void initState() {
    super.initState();
    _refreshOrders();
  }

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
      case 'pending':
      case 'por cumplir':
        return Colors.green;
      case 'canceled':
      case 'cancelado':
        return Colors.red;
      case 'completed':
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
              future: _ordersFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: colorScheme.primary));
                }
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("No orders registered."));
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

          headerStyle: HeaderStyle(
            titleTextStyle: TextStyle(color: colorScheme.onSurface, fontSize: 18),
            leftChevronIcon: Icon(Icons.chevron_left, color: colorScheme.onSurface),
            rightChevronIcon: Icon(Icons.chevron_right, color: colorScheme.onSurface),
            formatButtonTextStyle: TextStyle(color: colorScheme.onPrimary),
            formatButtonDecoration: BoxDecoration(
              color: colorScheme.primary,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          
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
                const SnackBar(content: Text("No events for this day")),
              );
            }
          },
          eventLoader: (day) => groupedOrders[_normalizeDate(day)] ?? [],
          calendarStyle: CalendarStyle(
            defaultTextStyle: TextStyle(color: colorScheme.onSurface), 
            weekendTextStyle: TextStyle(color: colorScheme.onSurface), 
            outsideTextStyle: TextStyle(color: colorScheme.onSurfaceVariant.withOpacity(0.5)), 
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
            title: Text("Events for ${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}"),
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
                onOrderUpdated: () {
                  Navigator.pop(context); 
                  _refreshOrders(); 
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
    if (_selectedFilter != 'All') {
      filteredOrders = allOrders.where((o) {
        String status = o.status?.toLowerCase() ?? '';
        if (_selectedFilter == 'Pending' && (status == 'pending' || status == 'por cumplir')) return true;
        if (_selectedFilter == 'Completed' && (status == 'completed' || status == 'completado')) return true;
        if (_selectedFilter == 'Canceled' && (status == 'canceled' || status == 'cancelado')) return true;
        return false;
      }).toList();
    }

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: ['All', 'Pending', 'Completed', 'Canceled'].map((filter) {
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
              ? const Center(child: Text("No records with this status."))
              : ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: filteredOrders.length,
                  itemBuilder: (context, index) {
                    return _buildOrderCard(
                      filteredOrders[index], 
                      colorScheme,
                      onOrderUpdated: _refreshOrders 
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildOrderCard(OrderDAO order, ColorScheme colorScheme, {required VoidCallback onOrderUpdated}) {
    final statusColor = _getStatusColor(order.status);
    
    IconData statusIcon = Icons.help_outline;
    if (order.status?.toLowerCase() == 'pending' || order.status?.toLowerCase() == 'por cumplir') {
      statusIcon = Icons.hourglass_top;
    } else if (order.status?.toLowerCase() == 'completed' || order.status?.toLowerCase() == 'completado') {
      statusIcon = Icons.check_circle;
    } else if (order.status?.toLowerCase() == 'canceled' || order.status?.toLowerCase() == 'cancelado') {
      statusIcon = Icons.cancel;
    }

    String displayDate = 'No date';
    if (order.deliveryDate != null) {
      displayDate = order.deliveryDate!.split('T')[0];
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
            Text("Employee: ${order.employeeEmail ?? 'Unknown'}"),
            Text("Total: \$${order.total?.toStringAsFixed(2) ?? '0.00'}"),
            const SizedBox(height: 4),
            InkWell(
              onTap: () async {
                DateTime initialDate = DateTime.now();
                if (order.deliveryDate != null) {
                  initialDate = DateTime.tryParse(order.deliveryDate!) ?? DateTime.now();
                }

                final pickedDate = await showDatePicker(
                  context: context,
                  initialDate: initialDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                );

                if (pickedDate != null) {
                  await ServicesDB().UPDATE(
                    data: {'delivery_date': pickedDate.toIso8601String()},
                    id: order.no!,
                    tblName: 'Orders',
                    column: 'no'
                  );
                  onOrderUpdated();
                }
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.calendar_month, size: 16, color: colorScheme.primary),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      "Delivery: $displayDate",
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
          trailing: PopupMenuButton<String>(
            tooltip: "Change Status",
            initialValue: order.status,
            onSelected: (String newStatus) async {
              if (newStatus == order.status) return; 
              
              await ServicesDB().UPDATE(
                data: {'status': newStatus}, 
                id: order.no!,
                tblName: 'Orders', 
                column: 'no' 
              );

              if (order.notify == true && order.no != null) {
                await NotificationService.showOrderNotification(order.no!, newStatus);
                
                if (newStatus == 'Completed' || newStatus == 'Canceled') {
                  await NotificationService.cancelReminder(order.no!);
                } else if (newStatus == 'Pending' && order.deliveryDate != null) {
                  await NotificationService.scheduleReminder(order.no!, DateTime.parse(order.deliveryDate!));
                }
              }
              
              onOrderUpdated();
            },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
            const PopupMenuItem<String>(value: 'Pending', child: Text('Pending')),
            const PopupMenuItem<String>(value: 'Completed', child: Text('Completed')),
            const PopupMenuItem<String>(value: 'Canceled', child: Text('Canceled')),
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
                Flexible(
                  child: Text(
                    order.status?.toUpperCase() ?? 'UNKNOWN',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 10),
                  ),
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