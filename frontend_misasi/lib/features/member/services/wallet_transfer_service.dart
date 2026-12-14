import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class WalletEntry {
  const WalletEntry({required this.amount, required this.type, required this.description, this.reference});
  final double amount;
  final String type;
  final String description;
  final String? reference;

  factory WalletEntry.fromJson(Map<String, dynamic> json) => WalletEntry(
    amount: double.tryParse('${json['amount'] ?? 0}') ?? 0,
    type: json['entry_type'] as String? ?? 'CREDIT',
    description: json['description'] as String? ?? 'Wallet transaction',
    reference: json['reference'] as String?,
  );
}

class WalletTransferRequest {
  const WalletTransferRequest({required this.id, required this.amount, required this.phone, required this.reason, required this.status, this.failureReason});
  final String id;
  final double amount;
  final String phone;
  final String reason;
  final String status;
  final String? failureReason;

  factory WalletTransferRequest.fromJson(Map<String, dynamic> json) => WalletTransferRequest(
    id: json['id'] as String? ?? '',
    amount: double.tryParse('${json['amount'] ?? 0}') ?? 0,
    phone: json['recipient_phone'] as String? ?? '',
    reason: json['reason'] as String? ?? '',
    status: json['status'] as String? ?? 'PENDING_APPROVAL',
    failureReason: json['failure_reason'] as String?,
  );
}

class WalletApprovalRequest {
  const WalletApprovalRequest({required this.id, required this.name, required this.phone, required this.amount, required this.reason, required this.status, required this.approvals});
  final String id;
  final String name;
  final String phone;
  final double amount;
  final String reason;
  final String status;
  final List<Map<String, dynamic>> approvals;

  factory WalletApprovalRequest.fromJson(Map<String, dynamic> json) => WalletApprovalRequest(
    id: json['id'] as String? ?? '', name: json['requester_name'] as String? ?? 'Member',
    phone: json['recipient_phone'] as String? ?? '', amount: double.tryParse('${json['amount'] ?? 0}') ?? 0,
    reason: json['reason'] as String? ?? '', status: json['status'] as String? ?? 'PENDING_APPROVAL',
    approvals: (json['approvals'] as List? ?? const []).whereType<Map>().map((e) => e.cast<String, dynamic>()).toList(),
  );
}

class WalletSummary {
  const WalletSummary({required this.available, required this.entries, required this.requests});
  final double available;
  final List<WalletEntry> entries;
  final List<WalletTransferRequest> requests;

  factory WalletSummary.fromJson(Map<String, dynamic> json) => WalletSummary(
    available: double.tryParse('${json['available'] ?? 0}') ?? 0,
    entries: (json['entries'] as List? ?? const [])
        .whereType<Map>().map((e) => WalletEntry.fromJson(e.cast<String, dynamic>())).toList(),
    requests: (json['requests'] as List? ?? const [])
        .whereType<Map>().map((e) => WalletTransferRequest.fromJson(e.cast<String, dynamic>())).toList(),
  );
}

class WalletTransferService {
  WalletTransferService({required this.accessToken, String? baseUrl, http.Client? client})
    : _baseUrl = baseUrl, _client = client ?? http.Client();
  final String accessToken;
  final String? _baseUrl;
  final http.Client _client;

  String get endpoint {
    if (_baseUrl != null && _baseUrl!.isNotEmpty) return _baseUrl!;
    const configured = String.fromEnvironment('API_BASE_URL');
    if (configured.isNotEmpty) return configured;
    return kIsWeb ? 'http://localhost:4000/api/v1' : 'http://192.168.173.219:4000/api/v1';
  }

  Map<String, String> get headers => {'Authorization': 'Bearer $accessToken', 'Content-Type': 'application/json'};

  Future<WalletSummary> fetchWallet() async {
    final response = await _client.get(Uri.parse('$endpoint/wallet-transfers/wallet'), headers: headers);
    return WalletSummary.fromJson(_decode(response));
  }

  Future<void> createTransfer({required String phone, required double amount, required String reason}) async {
    final response = await _client.post(
      Uri.parse('$endpoint/wallet-transfers'), headers: headers,
      body: jsonEncode({'phone': phone, 'amount': amount, 'reason': reason}),
    );
    _decode(response);
  }

  Future<List<WalletApprovalRequest>> fetchRequests() async {
    final response = await _client.get(Uri.parse('$endpoint/wallet-transfers'), headers: headers);
    final body = _decode(response);
    return (body['rows'] as List? ?? const []).whereType<Map>().map((item) => WalletApprovalRequest.fromJson(item.cast<String, dynamic>())).toList();
  }

  Future<void> decide({required String id, required String decision, String? note}) async {
    final response = await _client.post(Uri.parse('$endpoint/wallet-transfers/$id/decision'), headers: headers, body: jsonEncode({'decision': decision, if (note != null) 'note': note}));
    _decode(response);
  }

  Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic> body;
    try { body = (jsonDecode(response.body) as Map).cast<String, dynamic>(); } catch (_) { body = <String, dynamic>{}; }
    if (response.statusCode < 200 || response.statusCode >= 300) throw Exception(body['message'] as String? ?? 'Wallet request failed');
    return body;
  }
}
