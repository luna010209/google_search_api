import 'package:flutter/material.dart';
import 'google_place_service.dart';

class PlacesSearchScreen extends StatefulWidget {
  const PlacesSearchScreen({Key? key}) : super(key: key);

  @override
  State<PlacesSearchScreen> createState() => _PlacesSearchScreenState();
}

class _PlacesSearchScreenState extends State<PlacesSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _loading = false;
  List<Map<String, dynamic>> _results = [];

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.isEmpty) return;

    setState(() => _loading = true);
    try {
      final placeService = GooglePlaceService('AIzaSyBXtbjJ5kXjL6bpVGwbJlwkFutBpvtmX6k');

      final results = await placeService.searchPlaces(query);
      setState(() => _results = results);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tìm kiếm địa chỉ Việt Nam'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'Nhập địa chỉ hoặc tên địa điểm...',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _search,
                ),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (_) => _search(),
            ),
            const SizedBox(height: 16),
            if (_loading)
              const CircularProgressIndicator()
            else if (_results.isEmpty)
              const Text('Không có kết quả')
            else
              Expanded(
                child: ListView.builder(
                  itemCount: _results.length,
                  itemBuilder: (context, index) {
                    final place = _results[index];
                    return Card(
                      child: ListTile(
                        title: Text(place['name']),
                        subtitle: Text(place['address']),
                        trailing: Text(
                          '(${place['lat']?.toStringAsFixed(4)}, ${place['lng']?.toStringAsFixed(4)})',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
