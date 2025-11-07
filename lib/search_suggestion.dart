import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

class GooglePlaceAutocomplete extends StatefulWidget {
  final String apiKey;
  const GooglePlaceAutocomplete({super.key, required this.apiKey});

  @override
  State<GooglePlaceAutocomplete> createState() => _GooglePlaceAutocompleteState();
}

class _GooglePlaceAutocompleteState extends State<GooglePlaceAutocomplete> {
  final TextEditingController _controller = TextEditingController();
  final Dio _dio = Dio();
  List<dynamic> _predictions = [];
  Map<String, dynamic>? _selectedPlace;

  // 🔎 Hàm gợi ý địa điểm
  Future<void> _searchPlace(String input) async {
    if (input.isEmpty) {
      setState(() {
        _predictions = [];
        _selectedPlace = null;
      });
      return;
    }

    final url =
        'https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$input&key=${widget.apiKey}&language=vi&components=country:vn';

    try {
      final response = await _dio.get(url);
      if (response.statusCode == 200) {
        setState(() {
          _predictions = response.data['predictions'];
        });
      }
    } catch (e) {
      print('❌ Lỗi khi gọi autocomplete: $e');
    }
  }

  // 📍 Hàm lấy chi tiết địa điểm (lat/lng)
  Future<void> _getPlaceDetails(String placeId) async {
    final url =
        'https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&key=${widget.apiKey}&language=vi';

    try {
      final response = await _dio.get(url);
      if (response.statusCode == 200) {
        final result = response.data['result'];
        setState(() {
          _selectedPlace = {
            'name': result['name'],
            'address': result['formatted_address'],
            'lat': result['geometry']['location']['lat'],
            'lng': result['geometry']['location']['lng'],
          };
          _predictions = [];
          _controller.text = result['name'];
        });
      }
    } catch (e) {
      print('❌ Lỗi khi lấy chi tiết địa điểm: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tìm kiếm địa chỉ (Google Maps)"),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 🔍 TextField để nhập địa chỉ
            TextField(
              controller: _controller,
              onChanged: _searchPlace,
              decoration: InputDecoration(
                labelText: "Nhập địa điểm",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // 💡 Danh sách gợi ý
            if (_predictions.isNotEmpty)
              Expanded(
                child: ListView.builder(
                  itemCount: _predictions.length,
                  itemBuilder: (context, index) {
                    final p = _predictions[index];
                    return ListTile(
                      leading: const Icon(Icons.location_on, color: Colors.teal),
                      title: Text(p['structured_formatting']['main_text'] ?? ''),
                      subtitle: Text(p['description'] ?? ''),
                      onTap: () => _getPlaceDetails(p['place_id']),
                    );
                  },
                ),
              ),

            // 📋 Hiển thị thông tin chi tiết khi chọn địa điểm
            if (_selectedPlace != null && _predictions.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedPlace!['name'],
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _selectedPlace!['address'],
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '🌐 Vĩ độ: ${_selectedPlace!['lat']}',
                          style: const TextStyle(fontSize: 14),
                        ),
                        Text(
                          '🌐 Kinh độ: ${_selectedPlace!['lng']}',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
