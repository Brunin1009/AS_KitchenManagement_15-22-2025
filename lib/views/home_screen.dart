import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/product_viewmodel.dart';
import '../models/product.dart';
import '../utils/category_utils.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductViewModel>(context, listen: false).fetchProducts();
    });
  }

  void _showProductForm(BuildContext context, {Product? productToEdit}) {
    final bool isEditing = productToEdit != null;
    final nameController = TextEditingController(text: isEditing ? productToEdit.name : '');
    final quantityController = TextEditingController(text: isEditing ? productToEdit.quantity.toString() : '1');
    CategoryStyle? selectedCategory;
    
    // Set initial category if editing
    if (isEditing) {
       selectedCategory = CategoryUtils.getStyle(productToEdit.category);
    }
    
    final validCategories = CategoryUtils.categories;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: [
                  Icon(isEditing ? Icons.edit : Icons.add_circle, color: Theme.of(context).primaryColor),
                  const SizedBox(width: 10),
                  Text(
                    isEditing ? 'Edit Product' : 'New Product', 
                    style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor)
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Product Name',
                        prefixIcon: const Icon(Icons.shopping_bag_outlined),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.grey[50],
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<CategoryStyle>(
                      decoration: InputDecoration(
                        labelText: 'Category',
                        prefixIcon: const Icon(Icons.category_outlined),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.grey[50],
                      ),
                      value: selectedCategory,
                      // Ensure the selected value is actually in the list of items, otherwise dropdown errors
                      items: validCategories.map((style) {
                        return DropdownMenuItem(
                          value: style,
                          child: Row(
                            children: [
                              Icon(style.icon, color: style.color, size: 20),
                              const SizedBox(width: 8),
                              Text(style.label),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => selectedCategory = value);
                      },
                    ),
                     const SizedBox(height: 16),
                    TextField(
                      controller: quantityController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Quantity',
                        prefixIcon: const Icon(Icons.numbers),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                         filled: true,
                        fillColor: Colors.grey[50],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  onPressed: () {
                    if (nameController.text.isNotEmpty && selectedCategory != null && quantityController.text.isNotEmpty) {
                      final int qty = int.tryParse(quantityController.text) ?? 1;
                      
                      if (isEditing) {
                        final updatedProduct = Product(
                          id: productToEdit.id,
                          name: nameController.text,
                          category: selectedCategory!.id,
                          quantity: qty,
                          expirationDate: productToEdit.expirationDate
                        );
                        Provider.of<ProductViewModel>(context, listen: false).editProduct(updatedProduct);
                      } else {
                        Provider.of<ProductViewModel>(context, listen: false)
                            .addProduct(nameController.text, selectedCategory!.id, qty);
                      }
                      Navigator.pop(context);
                    }
                  },
                  child: Text(isEditing ? 'Save' : 'Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kitchen Inventory', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Consumer<ProductViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.errorMessage != null) {
            return Center(child: Text(viewModel.errorMessage!, style: const TextStyle(color: Colors.red)));
          }

          if (viewModel.products.isEmpty) {
            return const Center(child: Text('No products found. Add one!'));
          }

          final groupedMap = viewModel.groupedProducts;
          final sortedKeys = groupedMap.keys.toList()
            ..sort((a, b) {
               if (a.id == 'Otros') return 1;
               if (b.id == 'Otros') return -1;
               return a.label.compareTo(b.label);
            });

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: sortedKeys.length,
            itemBuilder: (context, index) {
              final categoryStyle = sortedKeys[index];
              final categoryProducts = groupedMap[categoryStyle]!;

              return Card(
                elevation: 0,
                color: Colors.white.withOpacity(0.8),
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    key: PageStorageKey(categoryStyle.id), // Preserves state
                    initiallyExpanded: false, // Collapsed by default
                    leading: CircleAvatar(
                      backgroundColor: categoryStyle.color.withOpacity(0.2),
                      child: Icon(categoryStyle.icon, color: categoryStyle.color),
                    ),
                    title: Text(
                      categoryStyle.label,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: categoryStyle.color.withOpacity(0.8),
                      ),
                    ),
                    trailing: Container(
                       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                       decoration: BoxDecoration(
                         color: categoryStyle.color.withOpacity(0.1),
                         borderRadius: BorderRadius.circular(12),
                       ),
                       child: Text(
                         '${categoryProducts.length}',
                         style: TextStyle(fontWeight: FontWeight.bold, color: categoryStyle.color),
                       ),
                    ),
                    children: categoryProducts.map((product) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Theme.of(context).scaffoldBackgroundColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: ListTile(
                          onTap: () => _showProductForm(context, productToEdit: product), // Open Edit Dialog on tap
                          title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline, size: 20),
                                color: const Color(0xFFD35400),
                                onPressed: () => viewModel.updateQuantity(product, -1),
                              ),
                              Text(
                                '${product.quantity}',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline, size: 20),
                                color: const Color(0xFF7DCEA0),
                                onPressed: () => viewModel.updateQuantity(product, 1),
                              ),
                               IconButton(
                                icon: const Icon(Icons.delete_outline, size: 20, color: Colors.grey),
                                onPressed: () => viewModel.deleteProduct(product.id!),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showProductForm(context),
        label: const Text('Add Product'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}


