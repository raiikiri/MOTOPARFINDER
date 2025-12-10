import 'package:flutter/material.dart';

// The application entry point must be the first function defined in the main file.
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

// Global list for simulated past orders (Used in BuyerProfileScreen)
final List<Map<String, String>> globalPastOrders = [
  {
    'title': 'High-Performance Brake Pads',
    'date': '2025-11-20',
    'status': 'Delivered',
    'price': '45.00'
  },
  {
    'title': 'Motorcycle Full-Face Helmet',
    'date': '2025-10-15',
    'status': 'Delivered',
    'price': '120.00'
  },
  {
    'title': 'Synthetic Engine Oil 1L',
    'date': '2025-09-01',
    'status': 'Delivered',
    'price': '15.50'
  },
];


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
  final Key profileKey = const ValueKey('profilePage'); // New Key

  late List<Widget> _pages;

  @override
  void initState() {
    super.initState();

    _pages = [
      HomePage(key: homeKey),
      OrdersPage(key: ordersKey, orderHistory: orderHistory),
      WishlistPage(key: wishlistKey),
      CartPage(key: cartKey, onCheckoutSuccess: addOrder),
      BuyerProfileScreen(key: profileKey), // Added Profile Screen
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
      // Re-initialize pages to update the list, especially for Profile data
      _pages = [
        HomePage(key: homeKey),
        OrdersPage(key: ordersKey, orderHistory: orderHistory),
        WishlistPage(key: wishlistKey),
        CartPage(key: cartKey, onCheckoutSuccess: addOrder),
        BuyerProfileScreen(key: profileKey), // Added Profile Screen
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    // Re-initialize pages here to capture updates in orderHistory, etc.
    _pages = [
      HomePage(key: homeKey),
      OrdersPage(key: ordersKey, orderHistory: orderHistory),
      WishlistPage(key: wishlistKey),
      CartPage(key: cartKey, onCheckoutSuccess: addOrder),
      BuyerProfileScreen(key: profileKey), // Added Profile Screen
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
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'), // New Profile Tab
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
                                  wishlistItems.any((w) => w['title'] == part['title'])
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
                                        .showSnackBar(const SnackBar(
                                            content: Text("Removed from wishlist")));
                                  } else {
                                    addToWishlist(part);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                            content: Text("Added to wishlist")));
                                  }
                                },
                              ),
                            ),
                            SizedBox(
                              height: 32,
                              child: ElevatedButton(
                                onPressed: () {
                                  addToCart(part);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text("Added to cart")));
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
                              color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16)),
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
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16, color: Colors.red),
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
                                Image.network(item['image']!,
                                    width: 40,
                                    height: 40,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) =>
                                        Container(
                                            width: 40,
                                            height: 40,
                                            color: Colors.grey,
                                            child: const Icon(Icons.error, size: 20))),
                                const SizedBox(width: 8),
                                Expanded(
                                    child: Text(item['title']!,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis)),
                                Text("Qty: $quantity",
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(width: 8),
                                Text("₱ $totalItemPrice",
                                    style: const TextStyle(color: Colors.black54)),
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
                    leading: Image.network(item['image']!,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                            width: 60, height: 60, color: Colors.grey, child: const Icon(Icons.error))),
                    title: Text(item['title']!),
                    subtitle: Text("₱ ${item['price']}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.shopping_cart),
                          onPressed: () {
                            addToCart(item);
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Added to cart")));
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
                          leading: Image.network(item['image']!,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                      width: 60,
                                      height: 60,
                                      color: Colors.grey,
                                      child: const Icon(Icons.error))),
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
                                Text(quantity.toString(),
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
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
                          const Text("Total:",
                              style:
                                  TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          Text("₱ ${totalPrice.toStringAsFixed(2)}",
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red)),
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
                              const SnackBar(
                                  content: Text("Checkout successful! See your Orders tab.")),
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

/* -------------------- BUYER PROFILE SCREEN (New Code) -------------------- */
// Helper widget for order status icons (To Ship, To Deliver, To Rate)
Widget _buildOrderStatusIcon(IconData icon, String label, int badgeCount) {
  return Expanded(
    child: Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 30, color: Colors.red),
            ),
            if (badgeCount > 0)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  child: Text(
                    badgeCount.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    ),
  );
}

// Helper widget for past order list items
Widget _buildPastOrderItem(String title, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 14)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    ),
  );
}

/* -------------------- BUYER PROFILE SCREEN (New Code) -------------------- */ 
class BuyerProfileScreen extends StatelessWidget {
  const BuyerProfileScreen({super.key});

  // Placeholder data - UPDATED to match the name in the image
  final String _username = "Niel John Elio";
  final String _followers = "10 Followers";
  final String _following = "27 Following";

  @override
  Widget build(BuildContext context) {
    // The content is wrapped in a Center and a Container to visually mimic the modal card 
    // from the user's image.

    return Scaffold(
      backgroundColor: Colors.grey.shade100, // Light gray background for contrast
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        automaticallyImplyLeading: false, 
      ),
      body: Center(
        child: Container(
          // Card dimensions and styling to match the image
          width: 380, // A fixed width for a modal-like appearance
          margin: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                // ignore: deprecated_member_use
                color: Colors.grey.withOpacity(0.3),
                spreadRadius: 2,
                blurRadius: 5,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // --- User Info Header ---
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.grey, // Profile photo placeholder
                    ),
                    const SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _username,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$_followers | $_following',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const Divider(height: 30, thickness: 1),

                // --- My Purchases (Order Status Icons) ---
                const Text(
                  'My purchases',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    // Icon mapping: Truck -> To ship, Scooter -> To Deliver, Flag -> To rate
                    _buildOrderStatusIcon(Icons.local_shipping, 'To ship', 0),
                    _buildOrderStatusIcon(Icons.delivery_dining, 'To Deliver', 1),
                    _buildOrderStatusIcon(Icons.rate_review, 'To rate', 3),
                  ],
                ),

                const Divider(height: 30, thickness: 1),

                // --- Past Orders List ---
                const Text(
                  'Past Orders',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                // Hardcoded list items based on the image
                _buildPastOrderItem('Yamaha Lube 20w50', '₱350.00'),
                _buildPastOrderItem('Full Face Helmet XL ', '₱500.00'),
                _buildPastOrderItem('Bar-End Mirror Set', '₱100.00'),
                
                const SizedBox(height: 30),

                // --- Logout Button ---
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // Navigate back to the WelcomeScreen (login) - assuming 'WelcomeScreen' is defined
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                        (Route<dynamic> route) => false,
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Logged out successfully.')),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red, // Red background
                      foregroundColor: Colors.white, // White text
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: const Text('Logout', style: TextStyle(fontSize: 16)),
                  ),
                ),
                
              ],
            ),
          ),
        ),
      ),
    );
  }
}
// END OF BUYER PROFILE SCREEN REPLACEMENT
/*SELLER CODE (merged below) - kept original classes and logic 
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

  const Review({
    required this.user,
    required this.date,
    required this.review,
    required this.rating,
    required this.size,
    required this.product
  });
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
  const Product(
    id: 'P001',
    name: 'Ceramic Brake Pad Set',
    price: 350.00,
    stock: 25,
    imageUrl: 'assets/brake_pad.png',
    category: 'Brakes',
    description: 'Compatible with Honda, Mazda, etc.'
  ),
  const Product(
    id: 'P002',
    name: 'Dynamic Rare Brake Parts Kit',
    price: 200.00,
    stock: 40,
    imageUrl: 'assets/brake_kit.png',
    category: 'Brakes',
    description: 'High-performance set.'
  ),
  const Product(
    id: 'P003',
    name: 'Steed Pro Full-Face Helmet (ECE)',
    price: 500.00,
    stock: 60,
    imageUrl: 'assets/helmet.png',
    category: 'Safety',
    description: 'Red and Black Rider Helmet.'
  ),
  const Product(
    id: 'P004',
    name: 'Yamaha Lube 20W50 Motorcycle Oil',
    price: 350.00,
    stock: 90,
    imageUrl: 'assets/oil.png',
    category: 'Engine',
    description: 'Synthetic blend oil.'
  ),
];

final List<Order> mockOrders = [
  const Order(
    id: 'O001',
    customer: 'Jason Castro',
    productName: 'Brake Pad Set',
    price: 350.00,
    quantity: 1,
    isApproved: false,
    imageUrl: 'assets/brake_pad.png'
  ),
  const Order(
    id: 'O002',
    customer: 'Diane Fernandez',
    productName: 'Full-Face Helmet (ECE)',
    price: 500.00,
    quantity: 1,
    isApproved: false,
    imageUrl: 'assets/helmet.png'
  ),
  const Order(
    id: 'O003',
    customer: 'Black Rider',
    productName: '20W50 Motorcycle Oil',
    price: 450.00,
    quantity: 2,
    isApproved: false,
    imageUrl: 'assets/oil.png'
  ),
];

final List<Review> mockReviews = [
  const Review(
    user: 'Niel John Elio',
    date: '2 hours ago',
    review: 'Goods kaayo ang helmet boss, og kanang nindot pud pagka package secure kaayo dli jud ni siya madali og damage. Satisfied kay kaayo ko boss!',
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

            const Text('Overview',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                                color: index.isEven
                                    ? Colors.blue.shade700
                                    : Colors.grey.shade400,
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
              Text(value,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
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
        selectedColor: Colors.red.shade100,
        labelStyle: TextStyle(
          color: isSelected ? Colors.red.shade900 : Colors.black,
        ),
        side: isSelected ? const BorderSide(color: Colors.red) : null,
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
  // We use this to force a rebuild when product data changes
  void _refreshProducts() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Products', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_box, color: Colors.red),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) =>
                        CreateEditProductScreen(onProductSaved: _refreshProducts)),
              );
            },
          ),
        ],
      ),
      body: mockProducts.isEmpty
          ? const Center(child: Text("No products listed yet."))
          : ListView.builder(
              padding: const EdgeInsets.all(10.0),
              itemCount: mockProducts.length,
              itemBuilder: (context, index) {
                final product = mockProducts[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Image.network(
                        product.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.error_outline),
                      ),
                    ),
                    title: Text(product.name,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                        'Stock: ${product.stock} | Price: ₱${product.price.toStringAsFixed(2)}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20, color: Colors.blue),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => CreateEditProductScreen(
                                      productToEdit: product,
                                      onProductSaved: _refreshProducts)),
                            );
                          },
                        ),
                        IconButton(
                          icon:
                              const Icon(Icons.delete, size: 20, color: Colors.red),
                          onPressed: () {
                            // Simple deletion logic
                            setState(() {
                              mockProducts.removeAt(index);
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('${product.name} deleted.')),
                            );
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

class CreateEditProductScreen extends StatefulWidget {
  final Product? productToEdit;
  final VoidCallback onProductSaved;
  const CreateEditProductScreen(
      {super.key, this.productToEdit, required this.onProductSaved});

  @override
  State<CreateEditProductScreen> createState() => _CreateEditProductScreenState();
}

class _CreateEditProductScreenState extends State<CreateEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late double _price;
  late String _description;
  late int _stockQty;
  late String _imageUrl;
  late String _category;

  final List<String> _categories = ['Engine', 'Brakes', 'Exhaust', 'Safety', 'Tires'];

  @override
  void initState() {
    super.initState();
    final product = widget.productToEdit;
    _name = product?.name ?? '';
    _price = product?.price ?? 0.0;
    _description = product?.description ?? '';
    _stockQty = product?.stock ?? 1;
    _imageUrl = product?.imageUrl ??
        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR_xNq4rY5p7S5-jY4o8X4x2W6Zf1nNl-wNnQ&s';
    _category = product?.category ?? _categories.first;
  }

  void _saveProduct() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      if (widget.productToEdit == null) {
        // Create new product
        final newProduct = Product(
          id: 'P${(mockProducts.length + 1).toString().padLeft(3, '0')}',
          name: _name,
          price: _price,
          description: _description,
          stock: _stockQty,
          imageUrl: _imageUrl,
          category: _category,
        );
        mockProducts.add(newProduct);
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Product "${newProduct.name}" published!')));
      } else {
        // Edit existing product
        final index = mockProducts.indexWhere((p) => p.id == widget.productToEdit!.id);
        if (index != -1) {
          mockProducts[index] = widget.productToEdit!.copyWith(
            name: _name,
            price: _price,
            description: _description,
            stock: _stockQty,
            imageUrl: _imageUrl,
            category: _category,
          );
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Product "$_name" updated!')));
        }
      }

      widget.onProductSaved();
      Navigator.pop(context); // Go back to the product list
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.productToEdit == null ? 'New Product' : 'Edit Product'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Image URL Field
              TextFormField(
                initialValue: _imageUrl,
                decoration: const InputDecoration(labelText: 'Image URL'),
                onSaved: (value) => _imageUrl = value!,
              ),
              const SizedBox(height: 10),
              // Name Field
              TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(labelText: 'Product Name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a name.';
                  }
                  return null;
                },
                onSaved: (value) => _name = value!,
              ),
              const SizedBox(height: 10),
              // Price Field
              TextFormField(
                initialValue: _price.toString(),
                decoration: const InputDecoration(labelText: 'Price (₱)'),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || double.tryParse(value) == null) {
                    return 'Please enter a valid price.';
                  }
                  return null;
                },
                onSaved: (value) => _price = double.parse(value!),
              ),
              const SizedBox(height: 20),
              // Category Dropdown
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: _categories.map((String category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _category = newValue!;
                  });
                },
                onSaved: (value) => _category = value!,
              ),
              const SizedBox(height: 20),
              // Description Field
              TextFormField(
                initialValue: _description,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
                onSaved: (value) => _description = value!,
              ),
              const SizedBox(height: 20),

              // Stock Quantity
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Stock Quantity:', style: TextStyle(fontSize: 16)),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(5),
                    ),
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

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveProduct,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: Text(
                      widget.productToEdit == null ? 'Publish Product' : 'Save Changes'),
                ),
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
  // Simple state update function for demo purposes
  void _updateOrder(String orderId, {required bool isApproved}) {
    setState(() {
      final index = widget.orders.indexWhere((order) => order.id == orderId);
      if (index != -1) {
        // Since Order is const, we can't modify it directly, we'd replace it in a real app or redefine the model.
        // For this demo, we'll just show the approval status change visually on the screen.
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Order $orderId has been ${isApproved ? "Approved" : "Cancelled"}.')),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pendingOrders =
        widget.orders.where((order) => !order.isApproved).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pending Orders', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: pendingOrders.isEmpty
          ? const Center(child: Text("No pending orders."))
          : ListView.builder(
              padding: const EdgeInsets.all(10.0),
              itemCount: pendingOrders.length,
              itemBuilder: (context, index) {
                final order = pendingOrders[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Order ID: ${order.id} - ${order.productName}',
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('Customer: ${order.customer}'),
                        Text(
                            'Quantity: ${order.quantity} @ ₱${order.price.toStringAsFixed(2)}'),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () =>
                                  _updateOrder(order.id, isApproved: false),
                              icon: const Icon(Icons.cancel, size: 18),
                              label: const Text('Cancel'),
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                  foregroundColor: Colors.white),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: () =>
                                  _updateOrder(order.id, isApproved: true),
                              icon: const Icon(Icons.check_circle, size: 18),
                              label: const Text('Approve'),
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white),
                            ),
                          ],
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

class SellerAccountScreen extends StatelessWidget {
  const SellerAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seller Account', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 50,
              child: Icon(Icons.store, size: 50),
            ),
            const SizedBox(height: 10),
            const Text('The Motor Shop',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Text('seller.motorshop@example.com',
                style: TextStyle(fontSize: 16, color: Colors.grey)),
            const Divider(height: 40),
            ListTile(
              leading: const Icon(Icons.info_outline, color: Colors.red),
              title: const Text('Store Details'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.local_shipping_outlined, color: Colors.red),
              title: const Text('Shipping Settings'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.star_border, color: Colors.red),
              title: const Text('Customer Reviews'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ReviewScreen()),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout'),
              onTap: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                  (Route<dynamic> route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final averageRating = mockReviews.fold(0.0, (sum, review) => sum + review.rating) /
        mockReviews.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Reviews', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Column(
                      children: [
                        Text(averageRating.toStringAsFixed(1),
                            style: const TextStyle(
                                fontSize: 48, fontWeight: FontWeight.bold)),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(5, (i) {
                            return Icon(
                              i < averageRating.floor()
                                  ? Icons.star
                                  : Icons.star_border,
                              color: Colors.amber,
                              size: 20,
                            );
                          }),
                        ),
                        Text('${mockReviews.length} reviews'),
                      ],
                    ),
                    const SizedBox(width: 30),
                    Expanded(
                      child: Column(
                        children: ratingDistribution.keys.map((star) {
                          final percentage = ratingDistribution[star]!;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2.0),
                            child: Row(
                              children: [
                                Text('$star star'),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: LinearProgressIndicator(
                                    value: percentage,
                                    backgroundColor: Colors.grey.shade300,
                                    color: Colors.amber,
                                    minHeight: 8,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text('${(percentage * 100).toInt()}%'),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 30),

            // Individual Reviews
            const Text('Recent Reviews',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            ...mockReviews.map((review) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 15.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Row(
                          children: List.generate(5, (i) {
                            return Icon(
                              i < review.rating.floor()
                                  ? Icons.star
                                  : Icons.star_border,
                              color: Colors.amber,
                              size: 16,
                            );
                          }),
                        ),
                        const SizedBox(width: 10),
                        Text(review.user,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Text(review.date,
                        style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 4),
                    Text('Product: ${review.product}'),
                    Text('Details: ${review.size}'),
                    const SizedBox(height: 4),
                    Text(review.review),
                    const Divider(),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}


