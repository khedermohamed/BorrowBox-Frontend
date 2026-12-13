import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../models/models.dart';

class ApiClient {
  final String baseUrl;
  final http.Client _http;
  String? _token;

  ApiClient({required this.baseUrl, http.Client? client}) : _http = client ?? http.Client();

  
  set token(String? value) => _token = value;
  
  String? get token => _token;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Uri _u(String path, [Map<String, String>? q]) => Uri.parse('$baseUrl$path').replace(
        queryParameters: (q?.isEmpty ?? true) ? null : q,
      );

  Future<Map<String, dynamic>> _send(http.Request req) async {
    try {
      final response = await _http.send(req).then(http.Response.fromStream);
      final body = response.body.isEmpty ? null : jsonDecode(response.body);
      if (response.statusCode >= 400) {
        final msg = body is Map && body['error'] != null 
            ? body['error'].toString() 
            : 'Something went wrong. Please try again.';
        throw ApiException(msg, response.statusCode);
      }
      return (body ?? const {}) as Map<String, dynamic>;
    } catch (e) {
      
      if (e is ApiException) rethrow;
      
      
      throw ApiException(
        'Network error: Unable to connect to the server. '
        'Please check your internet connection and ensure the backend is running.',
        0,
      );
    }
  }

  
  Future<List<dynamic>> _sendList(http.Request req) async {
    try {
      final response = await _http.send(req).then(http.Response.fromStream);
      final body = response.body.isEmpty ? null : jsonDecode(response.body);
      if (response.statusCode >= 400) {
        final msg = body is Map && body['error'] != null 
            ? body['error'].toString() 
            : 'Something went wrong. Please try again.';
        throw ApiException(msg, response.statusCode);
      }
      if (body is List) return body;
      if (body is Map && body['items'] is List) return body['items'] as List;
      if (body is Map && body['bookings'] is List) return body['bookings'] as List;
      return const [];
    } catch (e) {
      
      if (e is ApiException) rethrow;
      
      
      throw ApiException(
        'Network error: Unable to connect to the server. '
        'Please check your internet connection and ensure the backend is running.',
        0,
      );
    }
  }

  Future<List<dynamic>> getList(String path, {Map<String, String>? query}) =>
      _sendList(http.Request('GET', _u(path, query))..headers.addAll(_headers));

  Future<Map<String, dynamic>> get(String path, {Map<String, String>? query}) =>
      _send(http.Request('GET', _u(path, query))..headers.addAll(_headers));

  Future<Map<String, dynamic>> post(String path, {Object? body}) => _send(
        http.Request('POST', _u(path))
          ..headers.addAll(_headers)
          ..body = jsonEncode(body ?? const {}),
      );

  Future<Map<String, dynamic>> put(String path, {Object? body}) => _send(
        http.Request('PUT', _u(path))
          ..headers.addAll(_headers)
          ..body = jsonEncode(body ?? const {}),
      );

  Future<Map<String, dynamic>> patch(String path) => _send(
        http.Request('PATCH', _u(path))..headers.addAll(_headers),
      );

  Future<Map<String, dynamic>> delete(String path) => _send(
        http.Request('DELETE', _u(path))..headers.addAll(_headers),
      );
}

class BorrowBoxApi {
  final ApiClient client;
  BorrowBoxApi(this.client);

  
  Future<(User, String)> register(String fullName, String email, String password) async {
    final r = await client.post('/api/auth/register', body: {
      'fullName': fullName,
      'email': email,
      'password': password,
      'confirmPassword': password,
    });
    return (User.fromJson(r['user']), r['token'] as String);
  }

  Future<(User, String)> login(String email, String password) async {
    final r = await client.post('/api/auth/login', body: {'email': email, 'password': password});
    return (User.fromJson(r['user']), r['token'] as String);
  }

  Future<User> me() async => User.fromJson(await client.get('/api/auth/me'));

  
  Future<List<Item>> browse({String? search}) async {
    final list = await client.getList('/api/items', query: {if (search != null && search.isNotEmpty) 'search': search});
    return [for (final e in list) Item.fromJson(e as Map<String, dynamic>)];
  }

  Future<Item> item(String id) async => Item.fromJson(await client.get('/api/items/$id'));

  Future<List<Item>> myItems() async {
    final list = await client.getList('/api/items/mine');
    return [for (final e in list) Item.fromJson(e as Map<String, dynamic>)];
  }

  Future<Item> createItem({
    required String title,
    required String description,
    required String category,
    required double dailyRate,
    required String pickupLocation,
    String? imageUrl,
  }) async =>
      Item.fromJson(await client.post('/api/items', body: {
        'title': title,
        'description': description,
        'category': category,
        'dailyRate': dailyRate,
        'pickupLocation': pickupLocation,
        'imageUrl': imageUrl,
      }));

  Future<Item> updateItem(String id, {
    required String title,
    required String description,
    required String category,
    required double dailyRate,
    required String pickupLocation,
    String? imageUrl,
  }) async =>
      Item.fromJson(await client.put('/api/items/$id', body: {
        'title': title,
        'description': description,
        'category': category,
        'dailyRate': dailyRate,
        'pickupLocation': pickupLocation,
        'imageUrl': imageUrl,
      }));

  Future<void> setItemActive(String id, bool active) async {
    await client.patch('/api/items/$id/active/${active ? 'true' : 'false'}');
  }

  Future<void> deleteItem(String id) async => client.delete('/api/items/$id');

  
  Future<String> uploadImage(List<int> imageBytes, String fileName) async {
    final uri = client._u('/api/items/upload-image');
    final request = http.MultipartRequest('POST', uri);
    
    
    if (client._token != null) {
      request.headers['Authorization'] = 'Bearer ${client._token}';
    }
    
    
    final extension = fileName.toLowerCase().split('.').last;
    MediaType? contentType;
    if (extension == 'jpg' || extension == 'jpeg') {
      contentType = MediaType('image', 'jpeg');
    } else if (extension == 'png') {
      contentType = MediaType('image', 'png');
    } else if (extension == 'webp') {
      contentType = MediaType('image', 'webp');
    }
    
    request.files.add(http.MultipartFile.fromBytes(
      'file',
      imageBytes,
      filename: fileName,
      contentType: contentType,
    ));
    
    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode >= 400) {
        final body = response.body.isEmpty ? null : jsonDecode(response.body);
        final msg = body is Map && body['error'] != null 
            ? body['error'].toString() 
            : 'Image upload failed. Please try again.';
        throw ApiException(msg, response.statusCode);
      }
      
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return body['imageUrl'] as String;
    } catch (e) {
      if (e is ApiException) rethrow;
      
      throw ApiException(
        'Network error: Unable to upload image. '
        'Please check your internet connection and try again.',
        0,
      );
    }
  }

  
  Future<Booking> createBooking({required String itemId, required DateTime start, required DateTime end}) async =>
      Booking.fromJson(await client.post('/api/bookings', body: {
        'itemId': itemId,
        'startDate': _d(start),
        'endDate': _d(end),
      }));

  Future<List<Booking>> myBookings() async {
    final list = await client.getList('/api/bookings/mine');
    return [for (final e in list) Booking.fromJson(e as Map<String, dynamic>)];
  }

  Future<List<Booking>> incomingBookings() async {
    final list = await client.getList('/api/bookings/incoming');
    return [for (final e in list) Booking.fromJson(e as Map<String, dynamic>)];
  }

  Future<Booking> booking(String id) async => Booking.fromJson(await client.get('/api/bookings/$id'));

  Future<Booking> ownerAction(String id, String action) async =>
      Booking.fromJson(await client.post('/api/bookings/$id/$action'));

  Future<Booking> cancelBooking(String id) async =>
      Booking.fromJson(await client.post('/api/bookings/$id/cancel'));

  static String _d(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
