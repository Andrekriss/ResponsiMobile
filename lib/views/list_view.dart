import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/restoran_controller.dart';
import '../services/api_service.dart';
import 'detail_view.dart';

class ListFavView extends StatefulWidget {
  const ListFavView({super.key});
  @override
  State<ListFavView> createState() => _ListFavViewState();
}

class _ListFavViewState extends State<ListFavView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<RestoranController>().loadFavorites());
  }

  @override
  Widget build(BuildContext context) {
    final favs = context.watch<RestoranController>().favorites;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorit Saya', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.orange,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: favs.isEmpty 
        ? const Center(child: Text('Belum ada favorit'))
        : ListView.builder(
            itemCount: favs.length,
            itemBuilder: (context, index) {
              final r = favs[index];
              return Dismissible(
                key: Key(r.id),
                direction: DismissDirection.endToStart,
                background: Container(color: Colors.red, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20), child: const Icon(Icons.delete, color: Colors.white)),
                onDismissed: (_) => context.read<RestoranController>().toggleFavorite(r),
                child: ListTile(
                  leading: Image.network(ApiService().getImageUrl(r.pictureId), width: 80, fit: BoxFit.cover),
                  title: Text(r.name),
                  subtitle: Text('${r.city} ★ ${r.rating}'),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailView(id: r.id))),
                ),
              );
            },
          ),
    );
  }
}