import 'package:dio/dio.dart';

class GooglePlaceService {
  final Dio _dio = Dio();
  final String apiKey;

  GooglePlaceService(this.apiKey);

  Future<List<Map<String, dynamic>>> searchPlaces(String query) async {
    const url = 'https://places.googleapis.com/v1/places:searchText';

    try {
      final response = await _dio.post(
        url,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'X-Goog-Api-Key': apiKey,
            'X-Goog-FieldMask':
            'places.displayName,places.formattedAddress,places.location',
          },
        ),
        data: {
          'textQuery': query,
          'languageCode': 'vi',
          // 'maxResultCount': 10,
          'regionCode': 'VN',
        },
      );

      if (response.statusCode == 200 && response.data['places'] != null) {
        final places = (response.data['places'] as List)
            .map((p) => {
          'name': p['displayName']['text'],
          'address': p['formattedAddress'],
          'lat': p['location']['latitude'],
          'lng': p['location']['longitude'],
        })
            .toList();
        print(places);
        return places;
      } else {
        return [];
      }
    } catch (e) {
      print('❌ Lỗi khi tìm kiếm địa điểm: $e');
      return [];
    }
  }
}
