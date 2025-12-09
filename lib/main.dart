import 'package:flutter/material.dart';

void main() {
  runApp(const MotoParFinderApp());
}

/* -------------------- GLOBAL STATE AND HELPERS -------------------- */
// Global lists to simulate cart and wishlist storage across the app
List<Map<String, String>> cartItems = [];
List<Map<String, String>> wishlistItems = [];

// UPDATED: Global map to simulate database storage for user accounts
// Stores: username -> { "password": "...", "role": "Buyer"/"Seller" }
Map<String, Map<String, String>> userAccounts = {};

// A function type definition for the callback to notify listeners of a change
typedef StateChangeCallback = void Function();

// This will hold the function to call setState in MainScreen
StateChangeCallback? refreshMainScreen;

// Helper to add an item to the cart (increments quantity if already exists)
void addToCart(Map<String, String> item) {
  int index = cartItems.indexWhere((cartItem) => cartItem['title'] == item['title']);
  if (index != -1) {
    cartItems[index]['quantity'] =
        (int.parse(cartItems[index]['quantity'] ?? '1') + 1).toString();
  } else {
    cartItems.add({...item, 'quantity': '1'});
  }
  refreshMainScreen?.call();
}

// Helper to add an item to the wishlist
void addToWishlist(Map<String, String> item) {
  if (!wishlistItems.any((w) => w['title'] == item['title'])) {
    wishlistItems.add(item);
    refreshMainScreen?.call();
  }
}

// Helper to remove an item from the wishlist
void removeFromWishlist(String title) {
  wishlistItems.removeWhere((w) => w['title'] == title);
  refreshMainScreen?.call();
}

/* -------------------- MAIN APP -------------------- */
class MotoParFinderApp extends StatelessWidget {
  const MotoParFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MotoParFinder',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.red)
            .copyWith(secondary: Colors.red),
        primaryColor: Colors.red,
        fontFamily: 'Roboto',
      ),
      home: const WelcomeScreen(),
    );
  }
}

/* -------------------- WELCOME SCREEN (Login/Entry) -------------------- */
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  void _handleLogin() {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    if (!userAccounts.containsKey(username)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Account does not exist.")),
      );
      return;
    }

    final savedPassword = userAccounts[username]!["password"];
    final savedRole = userAccounts[username]!["role"];

    if (savedPassword != password) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid Username or Password.")),
      );
      return;
    }

    // Login successful - clear transient lists
    cartItems.clear();
    wishlistItems.clear();

    // ROLE-BASED REDIRECTION
    if (savedRole == "Buyer") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    } else if (savedRole == "Seller") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainAppScreen()),
      );
    } else {
      // fallback
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red.shade600,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.motorcycle, size: 100, color: Colors.white),
              const SizedBox(height: 15),
              const Text(
                "MotoParFinder",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                "Motor Parts Search\nand Listing App",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 40),

              // Login Fields
              _inputField(_usernameController, "Username"),
              const SizedBox(height: 15),
              _inputField(_passwordController, "Password", obscure: true),
              const SizedBox(height: 30),

              // Login Button
              _whiteButton(
                label: "Login",
                onTap: _handleLogin,
              ),
              const SizedBox(height: 20),

              // Sign Up Button
              _whiteButton(
                label: "Sign Up",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SignUpScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _whiteButton({required String label, required VoidCallback onTap}) {
    return SizedBox(
      width: 220,
      height: 48,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
        ),
        child: Text(label),
      ),
    );
  }

  Widget _inputField(TextEditingController controller, String hint,
      {bool obscure = false}) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: Colors.black87),
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}

/* -------------------- SIGNUP SCREEN -------------------- */
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String selectedRole = "Buyer";

  void _handleSignUp() {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Username and Password are required.")),
      );
      return;
    }

    if (userAccounts.containsKey(username)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Username already exists. Please choose another.")),
      );
      return;
    }

    // Save the new account with role
    userAccounts[username] = {
      "password": password,
      "role": selectedRole,
    };

    cartItems.clear();
    wishlistItems.clear();

    // Redirect user to the login screen
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Account created successfully! Please log in.")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red.shade600,
      body: Center(
        child: Container(
          width: 330,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _twoInputRow("First name", "Last name"),
                const SizedBox(height: 12),
                _inputField(_usernameController, "Username"), // Use controller
                const SizedBox(height: 12),
                _inputField(_passwordController, "Password", obscure: true), // Use controller
                const SizedBox(height: 12),
                _inputField(TextEditingController(), "Birth date"), // temporary
                const SizedBox(height: 20),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Select Role",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black26),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: DropdownButton<String>(
                    value: selectedRole,
                    isExpanded: true,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: "Buyer", child: Text("Buyer")),
                      DropdownMenuItem(value: "Seller", child: Text("Seller")),
                    ],
                    onChanged: (value) {
                      setState(() {
                        selectedRole = value!;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: _handleSignUp,
                    child: const Text("Create account"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _twoInputRow(String hint1, String hint2) {
    return Row(
      children: [
        Expanded(child: _inputField(TextEditingController(), hint1)),
        const SizedBox(width: 10),
        Expanded(child: _inputField(TextEditingController(), hint2)),
      ],
    );
  }

  Widget _inputField(TextEditingController controller, String hint,
      {bool obscure = false}) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.grey.shade200,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }
}

/* -------------------- MAIN SCREEN (Bottom Navigation Container) -------------------- */
// This screen holds the persistent data for all tabs.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  List<List<Map<String, String>>> orderHistory = [];

  void addOrder(List<Map<String, String>> newOrders) {
    if (newOrders.isNotEmpty) {
      setState(() {
        orderHistory.add(newOrders);
        _selectedIndex = 1;
      });
    }
  }

  final Key homeKey = const ValueKey('homePage');
  final Key ordersKey = const ValueKey('ordersPage');
  final Key wishlistKey = const ValueKey('wishlistPage');
  final Key cartKey = const ValueKey('cartPage');

  late List<Widget> _pages;

  @override
  void initState() {
    super.initState();

    _pages = [
      HomePage(key: homeKey),
      OrdersPage(key: ordersKey, orderHistory: orderHistory),
      WishlistPage(key: wishlistKey),
      CartPage(key: cartKey, onCheckoutSuccess: addOrder),
    ];

    refreshMainScreen = () {
      if (mounted) {
        setState(() {
          // Trigger rebuild
        });
      }
    };
  }

  @override
  void dispose() {
    refreshMainScreen = null;
    super.dispose();
  }

  void _onNavTap(int index) {
    setState(() {
      _selectedIndex = index;

      _pages = [
        HomePage(key: homeKey),
        OrdersPage(key: ordersKey, orderHistory: orderHistory),
        WishlistPage(key: wishlistKey),
        CartPage(key: cartKey, onCheckoutSuccess: addOrder),
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    _pages = [
      HomePage(key: homeKey),
      OrdersPage(key: ordersKey, orderHistory: orderHistory),
      WishlistPage(key: wishlistKey),
      CartPage(key: cartKey, onCheckoutSuccess: addOrder),
    ];

    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onNavTap,
        selectedItemColor: Colors.red,
        unselectedItemColor: Colors.black54,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Wishlist'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Cart'),
        ],
      ),
    );
  }
}

/* -------------------- HOME PAGE -------------------- */
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  final List<String> categories = const ['Engine', 'Brakes', 'Exhaust'];

  final List<Map<String, String>> featuredParts = const [
    {
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRaNs9mN-5MAOXIC8lfgRztLPB4tPl5r77nZA&s',
      'title': 'Performance Air Filter Kit',
      'price': '300',
    },
    {
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQNH-NdPvRiId86fARlvvMr2j3QXjmVugZ52g&s',
      'title': 'Wave Front Brake Motor',
      'price': '460',
    },
    {
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTnPA9ikFrCn48LM3R0-i624muWETyQRrVtiQ&s',
      'title': 'Carbon Slip-on Exhaust',
      'price': '400',
    },
    {
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQmU__vIc5Ph0qcpIUKC8z_tHfetVzV3IxOqw&s',
      'title': 'Sport Touring Rear Tire',
      'price': '500',
    },
  ];

  final List<Map<String, String>> recommended = const [
    {
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTbxkoZwgelS1bteqna7u_9SWX65yk9JYK6vA&s',
      'title': 'LED Protector',
      'price': '300',
    },
    {
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRjqrMe15rQ_a7GAQnLdSIPQcUm66C1MLegwQ&s',
      'title': 'Bar-End Mirror Set',
      'price': '100',
    },
    {
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTjC0uEJUOfNQG_Lm2cmAQNyjiJx1irBgJPtw&s',
      'title': 'Gold Chain & Sprocket',
      'price': '350',
    },
    {
      'image':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTugBFj7bpnVLcPxFU-kjK36MomoFs-maN13A&s',
      'title': 'Frame Slider',
      'price': '75',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        automaticallyImplyLeading: false,
        title: const Text('MotoParFinder', style: TextStyle(color: Colors.white)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: ListView(
          children: [
            // SEARCH BAR
            TextField(
              onSubmitted: (text) {},
              decoration: InputDecoration(
                hintText: 'Search motorcycle parts...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(40),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 10.0, horizontal: 10.0),
              ),
            ),
            const SizedBox(height: 16),
            // CATEGORIES
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: categories
                    .map((cat) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: OutlinedButton.icon(
                            onPressed: () {},
                            icon: Icon(cat == 'Engine'
                                ? Icons.settings
                                : cat == 'Brakes'
                                    ? Icons.circle
                                    : Icons.autorenew),
                            label: Text(cat),
                            style: OutlinedButton.styleFrom(
                              shape: const StadiumBorder(),
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                            ),
                          ),
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 20),
            // FEATURED
            const Text("Featured Parts",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: featuredParts.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.70,
              ),
              itemBuilder: (context, index) {
                final part = featuredParts[index];
                return Container(
                  decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius:
                            const BorderRadius.vertical(top: Radius.circular(12)),
                        child: Image.network(
                          part['image']!,
                          height: 100,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                  height: 100,
                                  color: Colors.grey,
                                  child:
                                      const Center(child: Text("Image Error"))),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                        child: Text(
                          part['title']!,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text("₱ ${part['price']!}",
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, color: Colors.red)),
                      ),
                      const Spacer(),
                      Padding(
                        padding:
                            const EdgeInsets.only(left: 8, right: 8, bottom: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: 32,
                              height: 32,
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: Icon(
                                  wishlistItems
                                          .any((w) => w['title'] == part['title'])
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: wishlistItems.any((w) => w['title'] == part['title'])
                                      ? Colors.red
                                      : Colors.grey[700],
                                  size: 20,
                                ),
                                onPressed: () {
                                  if (wishlistItems
                                      .any((w) => w['title'] == part['title'])) {
                                    removeFromWishlist(part['title']!);
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(const SnackBar(content: Text("Removed from wishlist")));
                                  } else {
                                    addToWishlist(part);
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(const SnackBar(content: Text("Added to wishlist")));
                                  }
                                },
                              ),
                            ),
                            SizedBox(
                              height: 32,
                              child: ElevatedButton(
                                onPressed: () {
                                  addToCart(part);
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(const SnackBar(content: Text("Added to cart")));
                                },
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                ),
                                child: const Text('Add'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            // RECOMMENDED
            const Text("Recommended For You",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recommended.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.90,
              ),
              itemBuilder: (context, index) {
                final part = recommended[index];
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius:
                            const BorderRadius.vertical(top: Radius.circular(12)),
                        child: Image.network(
                          part['image']!,
                          height: 100,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                  height: 100,
                                  color: Colors.grey,
                                  child:
                                      const Center(child: Text("Image Error"))),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                        child: Text(
                          part['title']!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text("₱ ${part['price']!}",
                          style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/* -------------------- ORDERS PAGE -------------------- */
class OrdersPage extends StatelessWidget {
  final List<List<Map<String, String>>> orderHistory;

  const OrdersPage({super.key, required this.orderHistory});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        title: const Text('Orders', style: TextStyle(color: Colors.white)),
      ),
      body: orderHistory.isEmpty
          ? const Center(child: Text("Your Order History will appear here"))
          : ListView.builder(
              itemCount: orderHistory.length,
              itemBuilder: (context, orderIndex) {
                final order = orderHistory[orderIndex];

                double orderTotal = 0;
                for (var item in order) {
                  final quantity = int.tryParse(item['quantity'] ?? '1') ?? 1;
                  final price = double.tryParse(item['price'] ?? '0') ?? 0;
                  orderTotal += quantity * price;
                }

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Order # ${orderHistory.length - orderIndex} (Total: ₱ ${orderTotal.toStringAsFixed(2)})",
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.red),
                        ),
                        const Divider(),
                        ...order.map((item) {
                          final quantity = int.tryParse(item['quantity'] ?? '1') ?? 1;
                          final price = double.tryParse(item['price'] ?? '0') ?? 0;
                          final totalItemPrice = (price * quantity).toStringAsFixed(2);

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Row(
                              children: [
                                Image.network(item['image']!, width: 40, height: 40, fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) =>
                                        Container(width: 40, height: 40, color: Colors.grey, child: const Icon(Icons.error, size: 20))),
                                const SizedBox(width: 8),
                                Expanded(child: Text(item['title']!, maxLines: 2, overflow: TextOverflow.ellipsis)),
                                Text("Qty: $quantity", style: const TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(width: 8),
                                Text("₱ $totalItemPrice", style: const TextStyle(color: Colors.black54)),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

/* -------------------- WISHLIST PAGE -------------------- */
class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        title: const Text('Wishlist', style: TextStyle(color: Colors.white)),
      ),
      body: wishlistItems.isEmpty
          ? const Center(child: Text("Your wishlist is empty"))
          : ListView.builder(
              itemCount: wishlistItems.length,
              itemBuilder: (context, index) {
                final item = wishlistItems[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: Image.network(item['image']!, width: 60, height: 60, fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(width: 60, height: 60, color: Colors.grey, child: const Icon(Icons.error))),
                    title: Text(item['title']!),
                    subtitle: Text("₱ ${item['price']}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.shopping_cart),
                          onPressed: () {
                            addToCart(item);
                            ScaffoldMessenger.of(context)
                                .showSnackBar(const SnackBar(content: Text("Added to cart")));
                            removeFromWishlist(item['title']!);
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () {
                            removeFromWishlist(item['title']!);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

/* -------------------- CART PAGE -------------------- */
class CartPage extends StatefulWidget {
  final void Function(List<Map<String, String>>) onCheckoutSuccess;

  const CartPage({super.key, required this.onCheckoutSuccess});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  double get totalPrice {
    double total = 0;
    for (var item in cartItems) {
      final quantity = int.tryParse(item['quantity'] ?? '1') ?? 1;
      final price = double.tryParse(item['price'] ?? '0') ?? 0;
      total += quantity * price;
    }
    return total;
  }

  void _refreshCart() {
    setState(() {});
    refreshMainScreen?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        title: const Text('Cart', style: TextStyle(color: Colors.white)),
      ),
      body: cartItems.isEmpty
          ? const Center(child: Text("Your cart is empty"))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      int quantity = int.tryParse(item['quantity'] ?? '1') ?? 1;
                      final price = double.tryParse(item['price'] ?? '0') ?? 0;
                      final totalItemPrice = (price * quantity).toStringAsFixed(2);

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: ListTile(
                          leading: Image.network(item['image']!, width: 60, height: 60, fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(width: 60, height: 60, color: Colors.grey, child: const Icon(Icons.error))),
                          title: Text(item['title']!),
                          subtitle: Text("Total: ₱ $totalItemPrice"),
                          trailing: SizedBox(
                            width: 130,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: () {
                                    setState(() {
                                      if (quantity > 1) {
                                        quantity--;
                                        cartItems[index]['quantity'] = quantity.toString();
                                      } else {
                                        cartItems.removeAt(index);
                                      }
                                    });
                                    _refreshCart();
                                  },
                                ),
                                Text(quantity.toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline),
                                  onPressed: () {
                                    setState(() {
                                      quantity++;
                                      cartItems[index]['quantity'] = quantity.toString();
                                    });
                                    _refreshCart();
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Checkout Section
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Total:", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          Text("₱ ${totalPrice.toStringAsFixed(2)}",
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            if (cartItems.isEmpty) return;

                            final itemsToOrder = List<Map<String, String>>.from(cartItems);
                            widget.onCheckoutSuccess(itemsToOrder);

                            cartItems.clear();

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Checkout successful! See your Orders tab.")),
                            );

                            _refreshCart();
                          },
                          icon: const Icon(Icons.payment),
                          label: const Text("Proceed to Checkout"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

/* -------------------------------------------------------------------
   SELLER CODE (merged below) - kept original classes and logic
   NOTE: removed the seller's own `main()` function so everything uses
   the single app entry above.
   -------------------------------------------------------------------*/

// =========================================================================
// 1. DATA MODELS (Simulating Database Schema)
// =========================================================================

class Review {
  final String user;
  final String date;
  final String review;
  final double rating;
  final String size;
  final String product;
  const Review({required this.user, required this.date, required this.review, required this.rating, required this.size, required this.product});
}

class Product {
  final String id;
  final String name;
  final double price;
  final String description;
  final int stock;
  final String imageUrl;
  final String category;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.stock,
    required this.imageUrl,
    required this.category,
  });

  Product copyWith({
    String? id,
    String? name,
    double? price,
    String? description,
    int? stock,
    String? imageUrl,
    String? category,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      description: description ?? this.description,
      stock: stock ?? this.stock,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
    );
  }
}

class Order {
  final String id;
  final String customer;
  final String productName;
  final double price;
  final int quantity;
  final bool isApproved;
  final String imageUrl;

  const Order({
    required this.id,
    required this.customer,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.isApproved,
    required this.imageUrl,
  });
}

// =========================================================================
// 2. MOCK DATA (Simulating Database Records)
// =========================================================================

// NOTE: This list is mutable and holds the state for CRUD operations.
var mockProducts = [
  const Product(id: 'P001', name: 'Ceramic Brake Pad Set', price: 1.00, stock: 25, imageUrl: 'assets/brake_pad.png', category: 'Brakes', description: 'Compatible with Honda, Mazda, etc.'),
  const Product(id: 'P002', name: 'Dynamic Rare Brake Parts Kit', price: 200.00, stock: 40, imageUrl: 'assets/brake_kit.png', category: 'Brakes', description: 'High-performance set.'),
  const Product(id: 'P003', name: 'Steed Pro Full-Face Helmet (ECE)', price: 150.00, stock: 60, imageUrl: 'assets/helmet.png', category: 'Safety', description: 'Red and Black Rider Helmet.'),
  const Product(id: 'P004', name: 'Yamaha Lube 20W50 Motorcycle Oil', price: 20.00, stock: 90, imageUrl: 'assets/oil.png', category: 'Engine', description: 'Synthetic blend oil.'),
];

final List<Order> mockOrders = [
  const Order(id: 'O001', customer: 'Jason Castro', productName: 'Brake Pad Set', price: 15.00, quantity: 1, isApproved: false, imageUrl: 'assets/brake_pad.png'),
  const Order(id: 'O002', customer: 'Diane Fernandez', productName: 'Full-Face Helmet (ECE)', price: 180.00, quantity: 1, isApproved: false, imageUrl: 'assets/helmet.png'),
  const Order(id: 'O003', customer: 'Black Rider', productName: '20W50 Motorcycle Oil', price: 20.00, quantity: 2, isApproved: false, imageUrl: 'assets/oil.png'),
];

final List<Review> mockReviews = [
  const Review(
    user: 'Niel John Elio',
    date: '2 hours ago',
    review: 'Goods kahwa ang helmet boss, og kanang nisulot pud pagka package secure kaayo dli jud ni siya madali og damage. Satisfied kay kaayo ko boss!',
    rating: 5.0,
    size: 'Sizs: S-XL, Matte Black',
    product: 'Steed Pro Full-Face Helmet (ECE)'
  ),
  const Review(
    user: 'Maria K.',
    date: '1 day ago',
    review: 'Delivered fast, but the stock level was wrong. Had to refund a part.',
    rating: 3.0,
    size: 'N/A',
    product: 'Ceramic Brake Pad Set'
  ),
  const Review(
    user: 'J. Dela Cruz',
    date: '3 days ago',
    review: 'Oil is original Yamaha product. Will order again.',
    rating: 5.0,
    size: '1 Liter',
    product: 'Yamaha Lube 20W50 Motorcycle Oil'
  ),
];

final Map<int, double> ratingDistribution = {
  5: 0.78,
  4: 0.16,
  3: 0.04,
  2: 0.01,
  1: 0.01,
};

// =========================================================================
// 3. SELLER MAIN APPLICATION & NAVIGATION (inside the single file)
// =========================================================================

class MainAppScreen extends StatefulWidget {
  const MainAppScreen({super.key});

  @override
  State<MainAppScreen> createState() => _MainAppScreenState();
}

class _MainAppScreenState extends State<MainAppScreen> {
  int _selectedIndex = 0;

  // List of screens to navigate to
  static final List<Widget> _widgetOptions = <Widget>[
    const SellerDashboardScreen(),
    const ProductListScreen(),
    PendingOrdersScreen(orders: mockOrders),
    const SellerAccountScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _widgetOptions.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.red,
        unselectedItemColor: Colors.black,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Overview'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag), label: 'Product'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Account'),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}

// =========================================================================
// 4. SELLER SCREEN IMPLEMENTATIONS
// =========================================================================

class SellerDashboardScreen extends StatefulWidget {
  const SellerDashboardScreen({super.key});

  @override
  State<SellerDashboardScreen> createState() => _SellerDashboardScreenState();
}

class _SellerDashboardScreenState extends State<SellerDashboardScreen> {
  String _selectedTimeframe = 'Weekly';
  final List<double> dailySales = [10000, 40000, 60000, 20000, 80000, 45000, 70000];
  final List<String> days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seller Dashboard', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildStatCard(context, 'Total Visitors', '889', '+4.6%', Colors.red),
                const SizedBox(width: 16),
                _buildStatCard(context, 'Total Orders', '624', '+2.5%', Colors.green),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Overview', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildTimeframeChip('Weekly'),
                _buildTimeframeChip('Monthly'),
                _buildTimeframeChip('Today'),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              height: 250,
              padding: const EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('100K', style: TextStyle(fontSize: 10, color: Colors.grey)),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(dailySales.length, (index) {
                        double normalizedHeight = dailySales[index] / 100000.0;
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              width: 15,
                              height: 150 * normalizedHeight,
                              decoration: BoxDecoration(
                                color: index.isEven ? Colors.blue.shade700 : Colors.grey.shade400,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(days[index], style: const TextStyle(fontSize: 10)),
                          ],
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
      BuildContext context, String title, String value, String change, Color color) {
    return Expanded(
      child: Card(
        color: Colors.white,
        elevation: 1,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                      change.contains('+')
                          ? Icons.arrow_upward
                          : Icons.arrow_downward,
                      color: color,
                      size: 14),
                  const SizedBox(width: 4),
                  Text(change, style: TextStyle(color: color, fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeframeChip(String label) {
    bool isSelected = _selectedTimeframe == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        selectedColor: Colors.red.shade700,
        backgroundColor: Colors.grey.shade200,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        onSelected: (selected) {
          if (selected) {
            setState(() {
              _selectedTimeframe = label;
            });
          }
        },
      ),
    );
  }
}

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  String _searchQuery = '';
  List<Product> get _currentProducts => mockProducts;

  List<Product> get _filteredProducts {
    if (_searchQuery.isEmpty) {
      return _currentProducts;
    }
    return _currentProducts.where((product) {
      return product.name.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  void _refreshProductList() {
    setState(() {});
  }

  void _deleteProduct(Product product) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Deletion'),
          content: Text('Are you sure you want to delete "${product.name}"? This cannot be undone.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel', style: TextStyle(color: Colors.black54)),
              onPressed: () {
                Navigator.of(context).pop();
                _refreshProductList();
              },
            ),
            TextButton(
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
              onPressed: () {
                setState(() {
                  mockProducts.removeWhere((p) => p.id == product.id);
                });
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${product.name} has been deleted.')),
                );
                _refreshProductList();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('List of Products', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddProductScreen()),
              ).then((_) => _refreshProductList());
            },
            icon: const Icon(Icons.add, color: Colors.red),
            label: const Text('Add Product', style: TextStyle(color: Colors.red)),
          )
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60.0),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey.shade200,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ),
      ),
      body: ListView.builder(
        itemCount: _filteredProducts.length,
        itemBuilder: (context, index) {
          final product = _filteredProducts[index];
          return _buildProductTile(context, product);
        },
      ),
    );
  }

  Widget _buildProductTile(BuildContext context, Product product) {
    return Dismissible(
      key: ValueKey(product.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) {
          _deleteProduct(product);
          return Future.value(false);
        }
        return Future.value(false);
      },
      child: ListTile(
        leading: Container(
          width: 60,
          height: 60,
          color: Colors.grey[200],
          child: const Center(child: Icon(Icons.image, color: Colors.grey)),
        ),
        title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Stock: ${product.stock}', style: const TextStyle(fontSize: 12)),
            Text('₱${product.price.toStringAsFixed(2)}', style: const TextStyle(color: Colors.red)),
          ],
        ),
        trailing: TextButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EditProductScreen(product: product),
              ),
            ).then((_) => _refreshProductList());
          },
          child: const Text('Edit', style: TextStyle(color: Colors.red)),
        ),
        onTap: () {
        },
      ),
    );
  }
}

class EditProductScreen extends StatefulWidget {
  final Product product;
  const EditProductScreen({super.key, required this.product});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _productName;
  late double _price;
  late String? _selectedCategory;
  late int _stockQty;
  late String _description;

  final List<String> categories = ['Brakes', 'Engine', 'Exhaust', 'Tires', 'Lights', 'Safety'];

  @override
  void initState() {
    super.initState();
    _productName = widget.product.name;
    _price = widget.product.price;
    _selectedCategory = widget.product.category;
    _stockQty = widget.product.stock;
    _description = widget.product.description;
  }

  void _saveProduct() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final updatedProduct = widget.product.copyWith(
        name: _productName,
        price: _price,
        category: _selectedCategory,
        stock: _stockQty,
        description: _description,
      );

      final index = mockProducts.indexWhere((p) => p.id == updatedProduct.id);
      if (index != -1) {
        setState(() {
          mockProducts[index] = updatedProduct;
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Product "${updatedProduct.name}" updated successfully!')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Product', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Product photos', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10.0),
              Container(
                height: 120,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.cloud_upload, color: Colors.red),
                      TextButton(
                        onPressed: () {
                        },
                        child: const Text('Change photo', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              TextFormField(
                initialValue: _productName,
                decoration: const InputDecoration(labelText: 'Product name'),
                onSaved: (value) => _productName = value ?? '',
                validator: (value) => value!.isEmpty ? 'Please enter a product name.' : null,
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  const SizedBox(width: 80, child: Text('Price', style: TextStyle(fontSize: 16))),
                  Expanded(
                    child: TextFormField(
                      initialValue: _price.toStringAsFixed(2),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        prefixText: '₱ ',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10.0),
                      ),
                      onSaved: (value) => _price = double.tryParse(value ?? '0.0') ?? 0.0,
                      validator: (value) => (double.tryParse(value ?? '0.0') ?? 0.0) <= 0 ? 'Price must be greater than 0.' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              const Text('Category', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10.0),
              Wrap(
                spacing: 8.0,
                children: categories.map((category) {
                  return ChoiceChip(
                    label: Text(category),
                    selected: _selectedCategory == category,
                    selectedColor: Colors.red.shade100,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = selected ? category : null;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              TextFormField(
                initialValue: _description,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Brand, material, warranty...',
                  border: OutlineInputBorder(),
                ),
                onSaved: (value) => _description = value ?? '',
              ),
              const SizedBox(height: 20),

              const Text('Available stocks', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10.0),
              Row(
                children: [
                  const Text('Qty: '),
                  Container(
                    decoration: BoxDecoration(border: Border.all(color: Colors.grey)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove, size: 20),
                          onPressed: () {
                            setState(() {
                              if (_stockQty > 1) _stockQty--;
                            });
                          },
                        ),
                        Text('$_stockQty'),
                        IconButton(
                          icon: const Icon(Icons.add, size: 20),
                          onPressed: () {
                            setState(() {
                              _stockQty++;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    onPressed: _saveProduct,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                    child: const Text('Update Product'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PendingOrdersScreen extends StatefulWidget {
  final List<Order> orders;
  const PendingOrdersScreen({super.key, required this.orders});

  @override
  State<PendingOrdersScreen> createState() => _PendingOrdersScreenState();
}

class _PendingOrdersScreenState extends State<PendingOrdersScreen> {
  late List<Order> _pendingOrders;

  @override
  void initState() {
    super.initState();
    _pendingOrders = List.from(widget.orders.where((o) => !o.isApproved));
  }

  void _approveOrder(Order order) {
    setState(() {
      _pendingOrders.removeWhere((o) => o.id == order.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pending Orders', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _pendingOrders.isEmpty
          ? const Center(child: Text('No Pending Orders!'))
          : ListView.builder(
              itemCount: _pendingOrders.length,
              itemBuilder: (context, index) {
                final order = _pendingOrders[index];
                return _buildOrderTile(order);
              },
            ),
    );
  }

  Widget _buildOrderTile(Order order) {
    return ListTile(
      leading: Container(
        width: 60,
        height: 60,
        color: Colors.grey[200],
        child: const Center(child: Icon(Icons.image, color: Colors.grey)),
      ),
      title: Text(order.customer, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(order.productName),
          Text('₱${order.price.toStringAsFixed(2)} x ${order.quantity}', style: const TextStyle(color: Colors.grey)),
        ],
      ),
      trailing: TextButton(
        onPressed: () => _approveOrder(order),
        child: const Text('Approve', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8.0),
    );
  }
}

class SellerAccountScreen extends StatelessWidget {
  const SellerAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    double totalRating = mockReviews.fold(0.0, (sum, review) => sum + review.rating);
    double averageRating = mockReviews.isEmpty ? 0.0 : totalRating / mockReviews.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seller Account', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black),
            onPressed: () {
              // return to login page
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.red,
                      child: Icon(Icons.store, color: Colors.white, size: 40),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Center(
                    child: Text(
                      'RiderParts PH',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Center(
                    child: Text(
                      'Motorcycle Parts Seller since 2021',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                  const Divider(height: 30),

                  const Text('Store Rating Overview', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        averageRating.toStringAsFixed(1),
                        style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.red),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: List.generate(5, (index) {
                              return Icon(
                                index < averageRating.floor() ? Icons.star : Icons.star_border,
                                color: Colors.amber,
                                size: 20,
                              );
                            }),
                          ),
                          Text('${mockReviews.length} Ratings'),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...ratingDistribution.entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2.0),
                      child: Row(
                        children: [
                          Text('${entry.key} Star'),
                          const SizedBox(width: 10),
                          Expanded(
                            child: LinearProgressIndicator(
                              value: entry.value,
                              backgroundColor: Colors.grey.shade300,
                              valueColor: const AlwaysStoppedAnimation<Color>(Colors.red),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text('${(entry.value * 100).toInt()}%'),
                        ],
                      ),
                    );
                  }),
                  const Divider(height: 30),

                  const Text('Quick Actions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  ListTile(
                    leading: const Icon(Icons.settings, color: Colors.black),
                    title: const Text('Store Settings'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {},
                  ),
                  ListTile(
                    leading: const Icon(Icons.analytics, color: Colors.black),
                    title: const Text('Performance Analytics'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {},
                  ),
                ],
              ),
            ),

            Container(
              color: Colors.grey.shade100,
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Latest Customer Reviews', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  ...mockReviews.map((review) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(review.user, style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text(review.date, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 16),
                              Text(review.rating.toStringAsFixed(1), style: const TextStyle(fontSize: 14)),
                              const SizedBox(width: 10),
                              Text('on ${review.product}', style: const TextStyle(fontSize: 14, color: Colors.black54)),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(review.review),
                        ],
                      ),
                    ),
                  )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  String _productName = '';
  double _price = 0.0;
  String? _selectedCategory;
  int _stockQty = 1;

  final List<String> categories = ['Brakes', 'Engine', 'Exhaust', 'Tires', 'Lights', 'Safety'];

  void _saveProduct() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final newProduct = Product(
        id: 'P${mockProducts.length + 1}',
        name: _productName,
        price: _price,
        description: 'New product added by seller.',
        stock: _stockQty,
        imageUrl: 'assets/new_product.png',
        category: _selectedCategory ?? 'Uncategorized',
      );

      mockProducts.add(newProduct);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product published successfully!')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Product', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Product photos (First photo is your product thumbnail)', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10.0),
              Container(
                height: 120,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.cloud_upload, color: Colors.red),
                      TextButton(
                        onPressed: () {
                        },
                        child: const Text('Upload a photo', style: TextStyle(color: Colors.red)),
                      ),
                      const Text('PNG, JPG, and GIF files works best.', style: TextStyle(fontSize: 10, color: Colors.grey)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              TextFormField(
                decoration: const InputDecoration(labelText: 'Product name'),
                onSaved: (value) => _productName = value ?? '',
                validator: (value) => value!.isEmpty ? 'Please enter a product name.' : null,
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  const SizedBox(width: 80, child: Text('Price', style: TextStyle(fontSize: 16))),
                  Expanded(
                    child: TextFormField(
                      initialValue: '0.00',
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        prefixText: '₱ ',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10.0),
                      ),
                      onSaved: (value) => _price = double.tryParse(value ?? '0.0') ?? 0.0,
                      validator: (value) => (double.tryParse(value ?? '0.0') ?? 0.0) <= 0 ? 'Price must be greater than 0.' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              const Text('Category', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10.0),
              Wrap(
                spacing: 8.0,
                children: categories.map((category) {
                  return ChoiceChip(
                    label: Text(category),
                    selected: _selectedCategory == category,
                    selectedColor: Colors.red.shade100,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = selected ? category : null;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              TextFormField(
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Brand, material, warranty...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),

              const Text('Available stocks', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10.0),
              Row(
                children: [
                  const Text('Qty: '),
                  Container(
                    decoration: BoxDecoration(border: Border.all(color: Colors.grey)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove, size: 20),
                          onPressed: () {
                            setState(() {
                              if (_stockQty > 1) _stockQty--;
                            });
                          },
                        ),
                        Text('$_stockQty'),
                        IconButton(
                          icon: const Icon(Icons.add, size: 20),
                          onPressed: () {
                            setState(() {
                              _stockQty++;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveProduct,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: const Text('Publish Product'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
