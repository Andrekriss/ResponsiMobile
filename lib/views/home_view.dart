import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';
import '../controllers/restoran_controller.dart';
import '../services/api_service.dart';
import 'detail_view.dart';
import 'list_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final TextEditingController _searchController = TextEditingController();
  final categories = ['Semua', 'Italia', 'Modern', 'Sunda', 'Jawa', 'Bali'];
  String selectedCategory = 'Semua';

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<RestoranController>().fetchList());
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RestoranController>();
    final user = context.watch<AuthController>().username;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Halo, $user!', style: const TextStyle(color: Colors.white, fontSize: 18)),
            const Text('Mau makan enak di mana?', style: TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
        backgroundColor: Colors.orange,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort, color: Colors.white),
            tooltip: 'Urutkan',
            onSelected: (value) {
              if (value == 'name_asc') {
                context.read<RestoranController>().sortRestaurants('name', true);
              } else if (value == 'name_desc') {
                context.read<RestoranController>().sortRestaurants('name', false);
              } else if (value == 'rating_desc') {
                context.read<RestoranController>().sortRestaurants('rating', false);
              } else if (value == 'rating_asc') {
                context.read<RestoranController>().sortRestaurants('rating', true);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'name_asc',
                child: Row(children: [Icon(Icons.arrow_upward, size: 16), SizedBox(width: 8), Text('Nama (A-Z)')]),
              ),
              const PopupMenuItem(
                value: 'name_desc',
                child: Row(children: [Icon(Icons.arrow_downward, size: 16), SizedBox(width: 8), Text('Nama (Z-A)')]),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'rating_desc',
                child: Row(children: [Icon(Icons.star, size: 16, color: Colors.orange), SizedBox(width: 8), Text('Rating Tertinggi')]),
              ),
              const PopupMenuItem(
                value: 'rating_asc',
                child: Row(children: [Icon(Icons.star_border, size: 16, color: Colors.grey), SizedBox(width: 8), Text('Rating Terendah')]),
              ),
            ],
          ),
          
          IconButton(
            icon: const Icon(Icons.favorite, color: Colors.white),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ListFavView())),
          ),
          
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              context.read<AuthController>().logout();
              Navigator.of(context).pushReplacementNamed('/');
            },
          )
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari nama resto atau kota...',
                prefixIcon: const Icon(Icons.search, color: Colors.orange),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => selectedCategory = 'Semua');
                          context.read<RestoranController>().searchLocal(''); 
                        },
                      )
                    : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              ),
              onChanged: (value) {
                setState(() => selectedCategory = 'Semua');
                context.read<RestoranController>().searchLocal(value);
              },
            ),
          ),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: categories.map((cat) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(cat),
                  selected: selectedCategory == cat,
                  selectedColor: Colors.orange,
                  labelStyle: TextStyle(color: selectedCategory == cat ? Colors.white : Colors.black),
                  onSelected: (val) {
                    setState(() {
                      selectedCategory = cat;
                      _searchController.clear(); 
                    });
                    context.read<RestoranController>().searchApi(cat == 'Semua' ? '' : cat);
                  },
                ),
              )).toList(),
            ),
          ),
          
          const SizedBox(height: 10),

          Expanded(
            child: controller.isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: () async {
                      await context.read<RestoranController>().fetchList();
                      _searchController.clear();
                      setState(() => selectedCategory = 'Semua');
                    },
                    child: controller.restaurants.isEmpty
                        ? const Center(child: Text('Restoran tidak ditemukan'))
                        : ListView.builder(
                            itemCount: controller.restaurants.length,
                            itemBuilder: (context, index) {
                              final r = controller.restaurants[index];
                              return Card(
                                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                elevation: 3,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.all(10),
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      ApiService().getImageUrl(r.pictureId),
                                      width: 80, height: 80, fit: BoxFit.cover,
                                      errorBuilder: (ctx, error, stackTrace) => 
                                        Container(width: 80, height: 80, color: Colors.grey[300], child: const Icon(Icons.broken_image)),
                                    ),
                                  ),
                                  title: Text(r.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 5),
                                      Row(
                                        children: [
                                          const Icon(Icons.location_on, size: 14, color: Colors.grey),
                                          Text(' ${r.city}', style: const TextStyle(fontSize: 13)),
                                        ],
                                      ),
                                      const SizedBox(height: 5),
                                      Row(children: [
                                        const Icon(Icons.star, size: 14, color: Colors.orange),
                                        Text(' ${r.rating}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                      ]),
                                    ],
                                  ),
                                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailView(id: r.id))),
                                ),
                              );
                            },
                          ),
                  ),
          )
        ],
      ),
    );
  }
}