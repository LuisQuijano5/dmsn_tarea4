import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tarea4/data/database/services_db.dart';
import 'package:tarea4/data/models/category.dart';
import 'package:tarea4/data/models/service.dart';
import 'package:tarea4/providers/category.dart';
import 'package:tarea4/ui/widgets/cart_badge.dart';
import 'package:tarea4/ui/widgets/service_card.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key}); 

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late Future<List<ServiceDAO>> _servicesFuture;
  late Future<List<CategoryDAO>> _categoriesFuture;

  @override
  void initState() {
    super.initState();
    _servicesFuture = ServicesDB().SELECT(tblName: 'Services', factory: ServiceDAO.fromMap);
    _categoriesFuture = ServicesDB().SELECT(tblName: 'Categories', factory: CategoryDAO.fromMap);
  }

  @override
  Widget build(BuildContext context) {
    final selectedCategoryId = context.watch<CategoryProvider>().selectedCategoryId;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200.0,
            floating: false,
            pinned: true,
            actions: [const CartBadge()],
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
                      "Our Services",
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
            delegate: _CategoryHeaderDelegate(categoriesFuture: _categoriesFuture), 
          ),
          FutureBuilder<List<ServiceDAO>>(
            future: _servicesFuture, 
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverToBoxAdapter(
                  child: Padding(padding: EdgeInsets.all(50.0), child: Center(child: CircularProgressIndicator())),
                );
              } 
              if (snapshot.hasError) {
                return SliverToBoxAdapter(child: Center(child: Text("Error: ${snapshot.error}")));
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const SliverToBoxAdapter(child: Center(child: Text("No services available right now.")));
              }

              // --- LÓGICA DE FILTRADO ---
              final allServices = snapshot.data!;
              
              // Si es 0 (app recién abierta), mostramos todo. Si no, filtramos por el ID seleccionado.
              final servicesList = selectedCategoryId == 0 
                  ? allServices 
                  : allServices.where((s) => s.idCategory == selectedCategoryId).toList();

              if (servicesList.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(50.0),
                    child: Center(child: Text("No hay servicios en esta categoría.")),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.all(10),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      return ServiceCard(service: servicesList[index]); 
                    },
                    childCount: servicesList.length, 
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CategoryHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Future<List<CategoryDAO>> categoriesFuture;

  _CategoryHeaderDelegate({required this.categoriesFuture}); 

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Builder(
      builder: (innerContext) {
        final theme = Theme.of(innerContext);
        final colorScheme = theme.colorScheme;

        return Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            border: Border(bottom: BorderSide(color: theme.dividerColor.withOpacity(0.05), width: 1)),
          ),
          child: FutureBuilder<List<CategoryDAO>>(
            future: categoriesFuture, 
            builder: (context, snapshot) {
              if(snapshot.hasData) {
                final List<CategoryDAO> categories = [
                  CategoryDAO()..id = 0..name = "Todos",
                  ...snapshot.data!
                ];

                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), 
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    
                    final selectedId = innerContext.watch<CategoryProvider>().selectedCategoryId;
                    final isSelected = selectedId == category.id;

                    return GestureDetector(
                      onTap: () {
                        innerContext.read<CategoryProvider>().selectCategory(category.id!);
                      },
                      child: _buildCategoryPill(category.name!, isSelected, colorScheme),
                    );
                  }
                );
              } else if (snapshot.hasError){
                return Center(child: Text(snapshot.error.toString()));
              } else {
                return const Center(child: CircularProgressIndicator());
              }
            }
          ),
        );
      }
    );
  }

  Widget _buildCategoryPill(String title, bool isSelected, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary : colorScheme.onSurface.withOpacity(0.08),
          borderRadius: BorderRadius.circular(25), 
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface.withOpacity(0.7),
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
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => false;
}