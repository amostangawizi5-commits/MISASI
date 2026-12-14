import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.status,
    this.imageFileId,
    this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final String status;
  final String? imageFileId;
  final DateTime? createdAt;

  factory Announcement.fromJson(Map<String, dynamic> json) => Announcement(
    id: json['id'] as String? ?? '',
    title: json['title'] as String? ?? 'MG2021 Announcement',
    body: json['body'] as String? ?? '',
    status: json['status'] as String? ?? '',
    imageFileId: json['image_file_id'] as String?,
    createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
  );
}

class AnnouncementService {
  AnnouncementService({
    required this.accessToken,
    String? baseUrl,
    http.Client? client,
  }) : _baseUrl = baseUrl,
       _client = client ?? http.Client();

  final String accessToken;
  final String? _baseUrl;
  final http.Client _client;

  String get endpoint {
    if (_baseUrl != null && _baseUrl!.isNotEmpty) return _baseUrl!;
    const configured = String.fromEnvironment('API_BASE_URL');
    if (configured.isNotEmpty) return configured;
    return kIsWeb
        ? 'http://localhost:4000/api/v1'
        : 'http://192.168.173.219:4000/api/v1';
  }

  Map<String, String> get _headers => {
    'Authorization': 'Bearer $accessToken',
    'Content-Type': 'application/json',
  };

  Future<List<Announcement>> fetchPublished() async {
    final response = await _client.get(
      Uri.parse('$endpoint/announcements?status=PUBLISHED'),
      headers: _headers,
    );
    final body = _decode(response);
    return (body['rows'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => Announcement.fromJson(item.cast<String, dynamic>()))
        .toList();
  }

  Future<List<Announcement>> fetchPending() async {
    final response = await _client.get(
      Uri.parse('$endpoint/announcements?status=DRAFT'),
      headers: _headers,
    );
    final body = _decode(response);
    return (body['rows'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => Announcement.fromJson(item.cast<String, dynamic>()))
        .toList();
  }

  Future<String> uploadImage(XFile image) async {
    final bytes = await image.readAsBytes();
    final request = http.MultipartRequest('POST', Uri.parse('$endpoint/files'))
      ..headers['Authorization'] = 'Bearer $accessToken'
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: image.name,
          contentType: _contentType(image.name),
        ),
      );
    final response = await http.Response.fromStream(await request.send());
    final body = _decode(response);
    return body['id'] as String;
  }

  Future<Announcement> create({
    required String title,
    required String body,
    String? imageFileId,
  }) async {
    final response = await _client.post(
      Uri.parse('$endpoint/announcements'),
      headers: _headers,
      body: jsonEncode({
        'title': title,
        'body': body,
        if (imageFileId != null) 'imageFileId': imageFileId,
        'targetAudience': 'ALL',
      }),
    );
    return Announcement.fromJson(_decode(response));
  }

  Future<void> publish(String id) async {
    final response = await _client.post(
      Uri.parse('$endpoint/announcements/$id/publish'),
      headers: _headers,
    );
    _decode(response);
  }

  Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic> body;
    try {
      body = (jsonDecode(response.body) as Map).cast<String, dynamic>();
    } catch (_) {
      body = <String, dynamic>{};
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        body['message'] as String? ?? 'Announcement request failed',
      );
    }
    return body;
  }

  MediaType _contentType(String filename) {
    final extension = filename.toLowerCase().split('.').last;
    return extension == 'png'
        ? MediaType('image', 'png')
        : MediaType('image', 'jpeg');
  }
}
