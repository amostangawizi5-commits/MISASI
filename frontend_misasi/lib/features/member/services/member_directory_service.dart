import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class DirectoryMember {
  const DirectoryMember({
    required this.id,
    required this.name,
    required this.isLeader,
    required this.roles,
    this.photoUrl,
    this.username,
    this.bio,
    this.location,
    this.occupation,
    this.isOnline,
    this.currentActivity,
    this.story,
    this.interests,
    this.galleryUrls,
    this.friendsCount,
    this.followersCount,
    this.joinedAt,
  });

  final String id;
  final String name;
  final bool isLeader;
  final List<String> roles;
  final String? photoUrl;
  final String? username;
  final String? bio;
  final String? location;
  final String? occupation;
  final bool? isOnline;
  final String? currentActivity;
  final String? story;
  final List<String>? interests;
  final List<String>? galleryUrls;
  final int? friendsCount;
  final int? followersCount;
  final DateTime? joinedAt;

  factory DirectoryMember.fromJson(Map<String, dynamic> json) {
    final roles = (json['roles'] as List? ?? const [])
        .whereType<Map>()
        .map((role) => role['name'] as String? ?? role['code'] as String? ?? '')
        .where((role) => role.isNotEmpty)
        .toList();
    return DirectoryMember(
      id: json['id'] as String? ?? '',
      name: json['full_name'] as String? ?? 'MG2021 Member',
      isLeader: json['is_leader'] as bool? ?? false,
      roles: roles,
      username: json['username'] as String?,
      photoUrl: (json['photo_url'] as String?)?.trim().isEmpty == true
          ? null
          : json['photo_url'] as String?,
      bio: json['bio'] as String?,
      location: json['location'] as String?,
      occupation: json['occupation'] as String?,
      isOnline: json['is_online'] as bool?,
      currentActivity: json['current_activity'] as String?,
      story: json['story'] as String?,
      interests: (json['interests'] as List?)?.whereType<String>().toList(),
      galleryUrls: (json['gallery_urls'] as List?)
          ?.whereType<String>()
          .toList(),
      friendsCount: json['friends_count'] as int?,
      followersCount: json['followers_count'] as int?,
      joinedAt: DateTime.tryParse(json['joined_at'] as String? ?? ''),
    );
  }
}

class MemberDirectoryService {
  MemberDirectoryService({http.Client? client, this.baseUrl, this.accessToken})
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

  Future<List<DirectoryMember>> fetchMembers() async {
    final response = await _client.get(
      Uri.parse('$endpoint/public/members'),
      headers: _headers,
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Unable to load members');
    }
    final body = (jsonDecode(response.body) as Map).cast<String, dynamic>();
    return (body['members'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => DirectoryMember.fromJson(item.cast<String, dynamic>()))
        .toList();
  }

  Map<String, String> get _headers =>
      accessToken == null ? const {} : {'Authorization': 'Bearer $accessToken'};
}
