import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../models/restoran_model.dart';
import '../controllers/restoran_controller.dart';
import '../controllers/auth_controller.dart';

class DetailView extends StatefulWidget {
  final String id;
  const DetailView({super.key, required this.id});

  @override
  State<DetailView> createState() => _DetailViewState();
}

class _DetailViewState extends State<DetailView> {
  final _reviewC = TextEditingController();
  
  RestaurantDetail? _restaurant;
  bool _isLoading = true;
  String _errorMsg = '';

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    try {
      final data = await ApiService().getDetail(widget.id);
      if (mounted) {
        setState(() {
          _restaurant = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMsg = 'Gagal memuat data';
          _isLoading = false;
        });
      }
    }
  }

  void _showReviewDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Tulis Review'),
          content: TextField(
            controller: _reviewC,
            decoration: const InputDecoration(
              hintText: 'Tulis komentar Anda...',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              onPressed: () async {
                if (_reviewC.text.isNotEmpty) {
                  final user = context.read<AuthController>().username;
                  
                  final newReviews = await context.read<RestoranController>().addReview(
                    widget.id, 
                    user, 
                    _reviewC.text
                  );
                  
                  Navigator.pop(context); 

                  if (newReviews != null) {
                    setState(() {
                      _restaurant!.customerReviews = newReviews;
                    });
                    
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Review berhasil dikirim!')),
                    );
                    _reviewC.clear();
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Gagal mengirim review')),
                    );
                  }
                }
              },
              child: const Text('Kirim', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showReviewDialog(context),
        backgroundColor: Colors.orange,
        child: const Icon(Icons.comment, color: Colors.white),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : _errorMsg.isNotEmpty
          ? Center(child: Text(_errorMsg))
          : _buildContent(),
    );
  }

  Widget _buildContent() {
    final r = _restaurant!;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 250,
          pinned: true,
          backgroundColor: Colors.orange,
          flexibleSpace: FlexibleSpaceBar(
            background: Image.network(
              ApiService().getImageUrl(r.pictureId),
              fit: BoxFit.cover,
            ),
          ),
          actions: [
            Consumer<RestoranController>(
              builder: (context, ctrl, _) => FutureBuilder<bool>(
                future: ctrl.isFavorite(r.id),
                builder: (context, snap) {
                  final isFav = snap.data ?? false;
                  return IconButton(
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.red : Colors.white,
                      size: 30,
                    ),
                    onPressed: () async {
                        await ctrl.toggleFavorite(r);
                        setState(() {}); 
                    },
                  );
                },
              ),
            )
          ],
        ),
        SliverList(
          delegate: SliverChildListDelegate([
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  Text('📍 ${r.city}  ★ ${r.rating}', style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 20),
                  const Text("Deskripsi", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  Text(r.description, textAlign: TextAlign.justify),
                  const SizedBox(height: 20),
                  
                  const Text("Makanan", style: TextStyle(fontWeight: FontWeight.bold)),
                  Wrap(spacing: 8, children: r.foods.map((e) => Chip(label: Text(e))).toList()),
                  const SizedBox(height: 10),
                  const Text("Minuman", style: TextStyle(fontWeight: FontWeight.bold)),
                  Wrap(spacing: 8, children: r.drinks.map((e) => Chip(label: Text(e))).toList()),
                  
                  const SizedBox(height: 20),
                  const Divider(thickness: 2),
                  const Text("Review Pelanggan", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 10),
                  
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: r.customerReviews.length,
                    itemBuilder: (context, index) {
                      final rev = r.customerReviews[r.customerReviews.length - 1 - index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.orange,
                            child: Text(rev.name.isNotEmpty ? rev.name[0].toUpperCase() : 'U', style: const TextStyle(color: Colors.white)),
                          ),
                          title: Text(rev.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(rev.review),
                              Text(rev.date, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            )
          ]),
        )
      ],
    );
  }
}