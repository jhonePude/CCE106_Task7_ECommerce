import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../data/product_data.dart';
import '../widgets/product_card.dart';
import '../widgets/category_button.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  int selectedIndex = 0;
  int currentNavIndex = 0;

  Set<Product> favorites = {};
   List<Product> cart = [];

  List<Product> get filteredProducts {
    if (selectedIndex == 1) {
      return products.where((p) => p.category == "Jackets").toList();
    }

    if (selectedIndex == 2) {
      return products.where((p) => p.category == "Sneakers").toList();
    }

    return products;
  }

  double get totalCartPrice {
    double total = 0;
    for (var item in cart) {
      total += double.parse(item.price);
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {

    Widget currentBody;
    if (currentNavIndex == 0) {
      currentBody = buildHome();
    } else if (currentNavIndex == 1) {
      currentBody = buildFavorites();
    } else {
      currentBody = buildCart(); 
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("E-Commerce Shop"),
      ),
      body: currentBody,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentNavIndex,
        onTap: (index) {
          setState(() {
            currentNavIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: "Favorite",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart), 
            label: "Cart"), 
        ],
      ),
    );
  }

  Widget buildHome() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            CategoryButton(
              title: "All",
              isSelected: selectedIndex == 0,
              onTap: () {
                setState(() {
                  selectedIndex = 0;
                });
              },
            ),
            CategoryButton(
              title: "Jackets",
              isSelected: selectedIndex == 1,
              onTap: () {
                setState(() {
                  selectedIndex = 1;
                });
              },
            ),
            CategoryButton(
              title: "Sneakers",
              isSelected: selectedIndex == 2,
              onTap: () {
                setState(() {
                  selectedIndex = 2;
                });
              },
            ),
          ],
        ),
        Expanded(
          child: GridView.builder(
            itemCount: filteredProducts.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.7,
            ),
            itemBuilder: (context, index) {
              Product product = filteredProducts[index];

              return ProductCard(
                product: product,
                isFavorite: favorites.contains(product),
                onFavorite: () {
                  setState(() {
                    if (favorites.contains(product)) {
                      favorites.remove(product);
                    } else {
                      favorites.add(product);
                    }
                  });
                },
                onAddToCart: () { // Added Add to Cart logic
                  setState(() {
                    cart.add(product);
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("${product.name} added to cart!")),
                  );
                }
              );
            },
          ),
        ),
      ],
    );
  }

  Widget buildFavorites() {
    return GridView.builder(
      itemCount: favorites.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
      ),
      itemBuilder: (context, index) {
        Product product = favorites.elementAt(index);

        return ProductCard(
          product: product,
          isFavorite: true,
          onFavorite: () {
            setState(() {
              favorites.remove(product);
            });
          },
          onAddToCart: () { // Added Add to Cart logic
            setState(() {
              cart.add(product);
            });
          },
        );
      },
    );
  }


 // sa build cart 
  Widget buildCart() {
    return Column(
      children: [
        Expanded(
          child: cart.isEmpty
              ? const Center(child: Text("Your cart is empty"))
              : ListView.builder(
                  itemCount: cart.length,
                  itemBuilder: (context, index) {
                    final item = cart[index];
                    return ListTile(
                      leading: Image.asset(item.image, width: 50),
                      title: Text(item.name),
                      subtitle: Text("\$${item.price}"),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            cart.removeAt(index);
                          });
                        },
                      ),
                    );
                  },
                ),
        ),
        if (cart.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              border: Border(top: BorderSide(color: Colors.grey[300]!)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Total:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text("\$${totalCartPrice.toStringAsFixed(2)}", style: const TextStyle(fontSize: 18, color: Colors.red, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () => showCheckoutDialog(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text("Checkout"),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // New Logic: Checkout Dialog
  void showCheckoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Checkout"),
        content: Text("Proceed to pay \$${totalCartPrice.toStringAsFixed(2)}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              setState(() {
                cart.clear();
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Purchase Successful!")),
              );
            },
            child: const Text("Confirm"),
          ),
        ],
      ),
    );
  }
}
