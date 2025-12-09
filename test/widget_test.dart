import 'package:flutter/material.dart';

void main() => runApp(const MotoParFinderApp());

class MotoParFinderApp extends StatelessWidget {
  const MotoParFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MotoParFinder',
      debugShowCheckedModeBanner: false,
      home: const HomePage(),
      theme: ThemeData(
        primaryColor: Colors.red,
        scaffoldBackgroundColor: Colors.white,
      ),
    );
  }
}

// ---------------------------------------------------------
// HOME PAGE
// ---------------------------------------------------------
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController searchController = TextEditingController();

  final List<String> categories = [
    'Engine',
    'Brakes',
    'Exhaust',
  ];

  final List<Map<String, String>> featuredParts = [
    {
      'image': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRaNs9mN-5MAOXIC8lfgRztLPB4tPl5r77nZA&s',
      'title': 'Performance Air Filter Kit',
      'price': '₱ 300.00',
    },
    {
      'image': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQNH-NdPvRiId86fARlvvMr2j3QXjmVugZ52g&s',
      'title': 'Brake Pads Set',
      'price': '₱ 250.00',
    },
    {
      'image': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTnPA9ikFrCn48LM3R0-i624muWETyQRrVtiQ&s',
      'title': 'Exhaust Pipe Stainless',
      'price': '₱ 700.00',
    },
    {
      'image': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQmU__vIc5Ph0qcpIUKC8z_tHfetVzV3IxOqw&s',
      'title': 'Engine Oil Fully Synthetic',
      'price': '₱ 450.00',
    },
  ];

  final List<Map<String, String>> recommended = [
    {
      'image': 'https://www.rs-motorcyclesolutions.de/images/product_images/original_images/motor-schutzrohre-mit-led-fuer-moto-guzzi-v-100-mandello-s-stelvio-2024_2.jpg',
      'title': 'LED Protector',
      'price': '₱ 300.00',
    },
    {
      'image': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRjqrMe15rQ_a7GAQnLdSIPQcUm66C1MLegwQ&s',
      'title': 'Bar-End Mirror Set',
      'price': '₱ 100.00',
    },
    {
      'image': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTjC0uEJUOfNQG_Lm2cmAQNyjiJx1irBgJPtw&s',
      'title': 'Gold Chain & Sprocket',
      'price': '₱ 350.00',
    },
    {
      'image': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTugBFj7bpnVLcPxFU-kjK36MomoFs-maN13A&s',
      'title': 'Frame Slider',
      'price': '₱ 75.00',
    },
  ];

  void openSearchResults(String keyword) {
    if (keyword.trim().isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchResultsPage(
          searchKeyword: keyword,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: Container(
          color: Colors.red,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Row(
            children: const [
              Text(
                'MotoParFinder',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              SizedBox(width: 10),
              Icon(Icons.motorcycle, color: Colors.black),
              Spacer(),
              CircleAvatar(
                backgroundColor: Colors.black,
                child: Icon(Icons.person, color: Colors.white),
              ),
            ],
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(12),
        child: ListView(
          children: [
            // SEARCH BAR
            TextField(
              controller: searchController,
              onSubmitted: openSearchResults,
              decoration: InputDecoration(
                hintText: 'Search motorcycle parts, brands, models...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: () => openSearchResults(searchController.text),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(40),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
              ),
            ),

            const SizedBox(height: 16),

            // CATEGORIES
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('Categories', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('See all', style: TextStyle(color: Colors.blue)),
              ],
            ),
            const SizedBox(height: 10),

            Row(
              children: categories.map((cat) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: OutlinedButton.icon(
                    onPressed: () => openSearchResults(cat),
                    icon: Icon(
                      cat == 'Engine'
                          ? Icons.settings
                          : cat == 'Brakes'
                              ? Icons.circle
                              : Icons.autorenew,
                      size: 18,
                    ),
                    label: Text(cat),
                    style: OutlinedButton.styleFrom(
                      shape: const StadiumBorder(),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // FEATURED PARTS
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text(
                  'Featured Parts',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text('View all', style: TextStyle(color: Colors.blue)),
              ],
            ),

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
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius:
                            const BorderRadius.vertical(top: Radius.circular(8)),
                        child: Image.network(
                          part['image']!,
                          height: 100,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          part['title']!,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          part['price']!,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 20),

            // RECOMMENDED
            const Text('Recommended for you',
                style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Based on your recent searches',
                style: TextStyle(color: Colors.grey[600], fontSize: 12)),

            const SizedBox(height: 10),

            SizedBox(
              height: 150,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: recommended.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final item = recommended[index];
                  return Container(
                    width: 120,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius:
                              const BorderRadius.vertical(top: Radius.circular(8)),
                          child: Image.network(
                            item['image']!,
                            height: 80,
                            width: 120,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(6),
                          child: Text(
                            item['title']!,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            item['price']!,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 70),
          ],
        ),
      ),

      // BOTTOM NAV
      bottomNavigationBar: Container(
        height: 60,
        color: Colors.red,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            navItem(Icons.home, "Home"),
            navItem(Icons.shopping_bag, "Orders"),
            navItem(Icons.favorite_border, "Wishlist"),
            navItem(Icons.shopping_cart, "Cart"),
          ],
        ),
      ),
    );
  }

  Widget navItem(IconData icon, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.black),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.black, fontSize: 12)),
      ],
    );
  }
}

// ---------------------------------------------------------
// SEARCH RESULTS PAGE
// ---------------------------------------------------------
class SearchResultsPage extends StatelessWidget {
  final String searchKeyword;

  const SearchResultsPage({super.key, required this.searchKeyword});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(searchKeyword),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            "Showing results for: $searchKeyword",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 16),

          ListTile(
            leading: const Icon(Icons.settings, size: 40),
            title: const Text("Motorcycle Part Example"),
            subtitle: const Text("₱ 250.00"),
            trailing: const Icon(Icons.arrow_forward_ios),
          ),
          const Divider(),

          ListTile(
            leading: const Icon(Icons.build, size: 40),
            title: const Text("Premium Brake Pads"),
            subtitle: const Text("₱ 350.00"),
            trailing: const Icon(Icons.arrow_forward_ios),
          ),
          const Divider(),

          ListTile(
            leading: const Icon(Icons.motorcycle, size: 40),
            title: const Text("Universal Exhaust Pipe"),
            subtitle: const Text("₱ 700.00"),
            trailing: const Icon(Icons.arrow_forward_ios),
          ),
        ],
      ),
    );
  }
}
