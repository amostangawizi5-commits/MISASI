import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

class CommunityReel {
  const CommunityReel({
    required this.id,
    required this.title,
    required this.mediaUrl,
    required this.authorName,
    this.body,
    this.mediaFileId,
    this.thumbnailUrl,
    this.createdAt,
  });

  final String id;
  final String title;
  final String mediaUrl;
  final String authorName;
  final String? body;
  final String? mediaFileId;
  final String? thumbnailUrl;
  final DateTime? createdAt;

  factory CommunityReel.fromJson(Map<String, dynamic> json) => CommunityReel(
    id: json['id'] as String? ?? '',
    title: json['title'] as String? ?? 'MG2021 Post',
    body: json['body'] as String?,
    mediaUrl: json['media_url'] as String? ?? '',
    mediaFileId: json['media_file_id'] as String?,
    thumbnailUrl: json['thumbnail_url'] as String?,
    authorName: json['author_name'] as String? ?? 'MG2021 Member',
    createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
  );
}

class ReelService {
  ReelService({http.Client? client, this.baseUrl, this.accessToken})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String? baseUrl;
  final String? accessToken;

  String get endpoint {
    if (baseUrl != null && baseUrl!.isNotEmpty) return baseUrl!;
    const configured = String.fromEnvironment('API_BASE_URL');
    if (configured.isNotEmpty) return configured;
    return kIsWeb
        ? 'http://localhost:4000/api/v1'
        : 'http://192.168.173.219:4000/api/v1';
  }

  Map<String, String> get _headers =>
      accessToken == null ? const {} : {'Authorization': 'Bearer $accessToken'};

  Map<String, String> get mediaHeaders => _headers;

  String fileUrl(String fileId) => '$endpoint/files/$fileId/download';

  Future<List<CommunityReel>> fetchPublished() async {
    final response = await _client.get(
      Uri.parse('$endpoint/public/reels'),
      headers: _headers,
    );
    final body = _decode(response);
    return (body['reels'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => CommunityReel.fromJson(item.cast<String, dynamic>()))
        .toList();
  }

  Future<String> uploadImage(XFile image) async {
    final request = http.MultipartRequest('POST', Uri.parse('$endpoint/files'))
      ..headers['Authorization'] = 'Bearer $accessToken'
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          await image.readAsBytes(),
          filename: image.name,
          contentType: image.name.toLowerCase().endsWith('.png')
              ? MediaType('image', 'png')
              : MediaType('image', 'jpeg'),
        ),
      );
    final response = await http.Response.fromStream(await request.send());
    return _decode(response)['id'] as String;
  }

  Future<void> create({
    required String title,
    required String body,
    String? imageFileId,
    String? mediaUrl,
  }) async {
    final response = await _client.post(
      Uri.parse('$endpoint/community/reels'),
      headers: {..._headers, 'Content-Type': 'application/json'},
      body: jsonEncode({
        'title': title,
        'body': body,
        if (imageFileId != null) 'imageFileId': imageFileId,
        if (mediaUrl != null && mediaUrl.isNotEmpty) 'mediaUrl': mediaUrl,
      }),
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
      throw Exception(body['message'] as String? ?? 'Post request failed');
    }
    return body;
  }
}
