import 'package:flutter/material.dart';
import 'package:tarea4/data/database/services_db.dart';
import 'package:tarea4/data/models/category.dart';
import 'package:tarea4/data/models/clientS.dart'; 
import 'package:tarea4/data/models/service.dart'; 

class DataScreen extends StatefulWidget {
  const DataScreen({super.key});

  @override
  State<DataScreen> createState() => _DataScreenState();
}

class _DataScreenState extends State<DataScreen> {
  int _selectedTab = 0; 
  late Future<List<dynamic>> _dataFuture; 

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  void _fetchData() {
    if (_selectedTab == 0) {
      _dataFuture = ServicesDB().SELECT(tblName: 'Clients', factory: ClientDAO.fromMap);
    } else if (_selectedTab == 1) {
      _dataFuture = ServicesDB().SELECT(tblName: 'Categories', factory: CategoryDAO.fromMap);
    } else {
      _dataFuture = ServicesDB().SELECT(tblName: 'Services', factory: ServiceDAO.fromMap);
    }
  }

  void _refreshData() {
    setState(() {
      _fetchData(); 
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFormModal(isEdit: false),
        backgroundColor: colorScheme.primary, 
        child: Icon(Icons.add, color: colorScheme.onPrimary),
      ),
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
                      "Data Management",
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
            delegate: _DataHeaderDelegate(
              selectedTab: _selectedTab,
              onTabChanged: (index) {
                setState(() {
                  _selectedTab = index;
                  _fetchData(); 
                });
              },
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(10),
            sliver: _buildDataList(colorScheme),
          ),
        ],
      ),
    );
  }

  Widget _buildDataList(ColorScheme colorScheme) {
    return FutureBuilder<List<dynamic>>(
      future: _dataFuture,
      builder: (context, snapshot) {
        if (_selectedTab == 0) return _buildListBody(snapshot, 'Client', colorScheme);
        if (_selectedTab == 1) return _buildListBody(snapshot, 'Category', colorScheme);
        return _buildListBody(snapshot, 'Service', colorScheme);
      },
    );
  }

  Widget _buildListBody(AsyncSnapshot snapshot, String type, ColorScheme colorScheme) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return SliverToBoxAdapter(child: Center(child: CircularProgressIndicator(color: colorScheme.primary)));
    }
    if (snapshot.hasError) {
      return SliverToBoxAdapter(
        child: Center(child: Text("Error: ${snapshot.error}", style: TextStyle(color: colorScheme.error))),
      );
    }
    if (!snapshot.hasData || snapshot.data.isEmpty) {
      return SliverToBoxAdapter(
        child: Center(child: Text("No $type data found.", style: TextStyle(color: colorScheme.onSurface))),
      );
    }

    final items = snapshot.data;

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final item = items[index];
          
          String itemName = "Unknown";
          String? subtitleText;

          if (type == 'Client') {
            itemName = "${item.name} ${item.lastName ?? ''}";
            subtitleText = item.email;
          } else if (type == 'Category') {
            itemName = item.name ?? "Unknown";
          } else if (type == 'Service') {
            itemName = item.name ?? "Unknown";
            subtitleText = "\$${item.unPrice?.toStringAsFixed(2) ?? '0.00'}"; 
          }

          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 10),
            color: colorScheme.surface, 
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: colorScheme.primaryContainer,
                child: Text(
                  '${item.id}', 
                  style: TextStyle(color: colorScheme.onPrimaryContainer, fontWeight: FontWeight.bold),
                ),
              ),

              title: Text(itemName, style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.onSurface)),
              subtitle: subtitleText != null 
                  ? Text(subtitleText, style: TextStyle(color: colorScheme.onSurfaceVariant)) 
                  : null,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.edit, color: colorScheme.primary),
                    onPressed: () => _showFormModal(isEdit: true, item: item),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete, color: colorScheme.error),
                    onPressed: () => _showDeleteConfirmation(context, item, type),
                  ),
                ],
              ),
            ),
          );
        },
        childCount: items.length,
      ),
    );
  }

 void _showDeleteConfirmation(BuildContext context, dynamic item, String type) {
    final colorScheme = Theme.of(context).colorScheme;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colorScheme.surface,
        title: Text("Confirm Delete", style: TextStyle(color: colorScheme.onSurface)),
        content: Text("Are you sure you want to delete this $type?", style: TextStyle(color: colorScheme.onSurfaceVariant)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel", style: TextStyle(color: colorScheme.primary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError, 
            ),
            onPressed: () async {
              String tblName = _selectedTab == 0 ? 'Clients' : (_selectedTab == 1 ? 'Categories' : 'Services');
              
              await ServicesDB().DELETE(id: item.id, tblName: tblName);
              
              if (context.mounted) {
                Navigator.pop(context); 
                _refreshData(); 
              }
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  void _showFormModal({required bool isEdit, dynamic item}) {
    final colorScheme = Theme.of(context).colorScheme;
    String typeName = _selectedTab == 0 ? 'Client' : (_selectedTab == 1 ? 'Category' : 'Service');
    final nameCtrl = TextEditingController(text: isEdit ? item.name : '');
    
    final lastNameCtrl = TextEditingController(text: isEdit && _selectedTab == 0 ? item.lastName : '');
    final birthCtrl = TextEditingController(text: isEdit && _selectedTab == 0 ? item.birth : '');
    final emailCtrl = TextEditingController(text: isEdit && _selectedTab == 0 ? item.email : '');
    final phoneCtrl = TextEditingController(text: isEdit && _selectedTab == 0 ? item.phone : '');
    final addressCtrl = TextEditingController(text: isEdit && _selectedTab == 0 ? item.address : '');
    
    final descCtrl = TextEditingController(text: isEdit && _selectedTab != 0 ? item.description : '');
    
    final priceCtrl = TextEditingController(text: isEdit && _selectedTab == 2 ? item.unPrice?.toString() : '');
    final idCatCtrl = TextEditingController(text: isEdit && _selectedTab == 2 ? item.idCategory?.toString() : '');

    bool isAvailable = true;
    if (isEdit && _selectedTab == 2) {
      isAvailable = (item.available == 1 || item.available == true);
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: colorScheme.surface, 
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (BuildContext innerContext, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(innerContext).viewInsets.bottom,
                left: 20, right: 20, top: 20,
              ),
              child: SingleChildScrollView( 
                child: Column(
                  spacing: 15,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isEdit ? "Edit $typeName" : "Add New $typeName",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: colorScheme.onSurface),
                    ),
                    const SizedBox(height: 15),
                    
                    if (_selectedTab == 0) ...[
                      TextFormField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Name")),
                      TextFormField(controller: lastNameCtrl, decoration: const InputDecoration(labelText: "Last Name")),
                      TextFormField(controller: birthCtrl, decoration: const InputDecoration(labelText: "Birth Date (YYYY-MM-DD)")),
                      TextFormField(controller: emailCtrl, decoration: const InputDecoration(labelText: "Email"), keyboardType: TextInputType.emailAddress),
                      TextFormField(controller: phoneCtrl, decoration: const InputDecoration(labelText: "Phone"), keyboardType: TextInputType.phone),
                      TextFormField(controller: addressCtrl, decoration: const InputDecoration(labelText: "Address")),
                      
                    ] else if (_selectedTab == 1) ...[
                      TextFormField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Category Name")),
                      TextFormField(controller: descCtrl, decoration: const InputDecoration(labelText: "Description"), maxLines: 2),
                      
                    ] else ...[
                      TextFormField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Service Name")),
                      TextFormField(controller: descCtrl, decoration: const InputDecoration(labelText: "Description"), maxLines: 2),
                      TextFormField(
                        controller: priceCtrl,
                        decoration: const InputDecoration(labelText: "Unit Price (\$)", prefixText: "\$ "), 
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                      TextFormField(
                        controller: idCatCtrl,
                        decoration: const InputDecoration(labelText: "Category ID"), 
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 10),
                      SwitchListTile(
                        title: const Text("Available"),
                        subtitle: Text(isAvailable ? "Active for sale" : "Currently inactive"),
                        value: isAvailable,
                        activeColor: colorScheme.primary,
                        onChanged: (bool value) {
                          setModalState(() { isAvailable = value; });
                        },
                      ),
                    ],

                    const SizedBox(height: 20),

                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.primary,
                        foregroundColor: colorScheme.onPrimary,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      onPressed: () async {
                        FocusManager.instance.primaryFocus?.unfocus();

                        Map<String, dynamic> dataToSave = {};
                        String tblName = '';

                        if (_selectedTab == 0) {
                          tblName = 'Clients';
                          dataToSave = {
                            'name': nameCtrl.text,
                            'lastName': lastNameCtrl.text, 
                            'birth': birthCtrl.text,
                            'email': emailCtrl.text,
                            'phone': phoneCtrl.text,
                            'address': addressCtrl.text,
                          };
                        } else if (_selectedTab == 1) {
                          tblName = 'Categories';
                          dataToSave = {
                            'name': nameCtrl.text,
                            'description': descCtrl.text,
                          };
                        } else if (_selectedTab == 2) {
                          tblName = 'Services';
                          dataToSave = {
                            'name': nameCtrl.text,
                            'description': descCtrl.text,
                            'un_price': double.tryParse(priceCtrl.text) ?? 0.0,
                            'id_category': int.tryParse(idCatCtrl.text) ?? 1,
                            'available': isAvailable ? 1 : 0, 
                          };
                        }

                        if (isEdit) {
                          await ServicesDB().UPDATE(data: dataToSave, id: item.id, tblName: tblName);
                        } else {
                          await ServicesDB().INSERT(dataToSave, tblName);
                        }

                        if (context.mounted) {
                          Navigator.pop(innerContext, true); 
                        }
                      },
                      child: const Text("Save", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          }
        );
      },
    ).then((result) async {
      if (result == true) {
        _refreshData();
      }

      await Future.delayed(const Duration(milliseconds: 350));
      if (!mounted) return;

      nameCtrl.dispose();
      lastNameCtrl.dispose();
      birthCtrl.dispose();
      emailCtrl.dispose();
      phoneCtrl.dispose();
      addressCtrl.dispose();
      descCtrl.dispose();
      priceCtrl.dispose();
      idCatCtrl.dispose();
    });
  }
}


class _DataHeaderDelegate extends SliverPersistentHeaderDelegate {
  final int selectedTab;
  final Function(int) onTabChanged;

  _DataHeaderDelegate({
    required this.selectedTab,
    required this.onTabChanged,
  });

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
            border: Border(
              bottom: BorderSide(color: theme.dividerColor.withOpacity(0.05), width: 1),
            ),
          ),
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            children: [
              _buildPill("Clients", 0, colorScheme, isDark),
              _buildPill("Categories", 1, colorScheme, isDark),
              _buildPill("Services", 2, colorScheme, isDark), 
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
            color: isSelected 
                ? colorScheme.primary 
                : (isDark ? Colors.grey[800] : Colors.grey[300]),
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
  bool shouldRebuild(covariant _DataHeaderDelegate oldDelegate) {
    return oldDelegate.selectedTab != selectedTab;
  }
}