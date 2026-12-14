import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class Contribution {
  const Contribution({
    required this.id,
    required this.title,
    required this.amount,
    required this.collected,
  });

  final String id;
  final String title;
  final double amount;
  final double collected;

  factory Contribution.fromJson(Map<String, dynamic> json) => Contribution(
    id: json['id'] as String? ?? '',
    title: json['title'] as String? ?? 'Contribution',
    amount: double.tryParse('${json['amount'] ?? 0}') ?? 0,
    collected: double.tryParse('${json['collected'] ?? 0}') ?? 0,
  );
}

class ContributionBalance {
  const ContributionBalance({
    required this.requiredAmount,
    required this.paid,
    required this.outstanding,
  });

  final double requiredAmount;
  final double paid;
  final double outstanding;

  factory ContributionBalance.fromJson(Map<String, dynamic> json) =>
      ContributionBalance(
        requiredAmount: double.tryParse('${json['required_amount'] ?? 0}') ?? 0,
        paid: double.tryParse('${json['paid'] ?? 0}') ?? 0,
        outstanding: double.tryParse('${json['outstanding'] ?? 0}') ?? 0,
      );
}

class ContributionPayment {
  const ContributionPayment({
    required this.id,
    required this.amount,
    required this.reference,
    required this.status,
    required this.title,
    this.createdAt,
    this.provider,
    this.receipt,
  });

  final double amount;
  final String id;
  final String reference;
  final String status;
  final String title;
  final DateTime? createdAt;
  final String? provider;
  final String? receipt;

  factory ContributionPayment.fromJson(Map<String, dynamic> json) =>
      ContributionPayment(
        id: json['id'] as String? ?? '',
        amount: double.tryParse('${json['amount'] ?? 0}') ?? 0,
        reference: json['reference'] as String? ?? '',
        status: json['status'] as String? ?? 'PENDING_VERIFICATION',
        title: json['contribution_title'] as String? ?? 'Contribution',
        createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
        provider: json['provider'] as String?,
        receipt: json['psp_receipt'] as String?,
      );
}

class PushPaymentResult {
  const PushPaymentResult({required this.paymentId, required this.message});
  final String paymentId;
  final String message;
}

class ContributionService {
  ContributionService({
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

  Map<String, String> get headers => {
    'Authorization': 'Bearer $accessToken',
    'Content-Type': 'application/json',
  };

  Future<List<Contribution>> fetchActive() async {
    final response = await _client.get(
      Uri.parse('$endpoint/contributions?isActive=true'),
      headers: headers,
    );
    final body = _decode(response);
    return (body['rows'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => Contribution.fromJson(item.cast<String, dynamic>()))
        .toList();
  }

  Future<ContributionBalance> fetchBalance(String contributionId) async {
    final response = await _client.get(
      Uri.parse('$endpoint/contributions/$contributionId/my-balance'),
      headers: headers,
    );
    return ContributionBalance.fromJson(_decode(response));
  }

  Future<List<ContributionPayment>> fetchMyPayments() async {
    final response = await _client.get(
      Uri.parse('$endpoint/payments/mine'),
      headers: headers,
    );
    final body = _decode(response);
    return (body['rows'] as List? ?? const [])
        .whereType<Map>()
        .map(
          (item) => ContributionPayment.fromJson(item.cast<String, dynamic>()),
        )
        .toList();
  }

  Future<PushPaymentResult> initiatePush({
    required String contributionId,
    required String phone,
    required double amount,
  }) async {
    final response = await _client.post(
      Uri.parse('$endpoint/payments/push'),
      headers: headers,
      body: jsonEncode({
        'contributionId': contributionId,
        'phone': phone,
        'amount': amount,
      }),
    );
    final body = _decode(response);
    return PushPaymentResult(
      paymentId: body['paymentId'] as String? ?? '',
      message: body['message'] as String? ?? 'Payment prompt sent to your phone.',
    );
  }

  Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic> body;
    try {
      body = (jsonDecode(response.body) as Map).cast<String, dynamic>();
    } catch (_) {
      body = <String, dynamic>{};
    }
    if (response.statusCode < 200 || response.statusCode >= 300)
      throw Exception(
        body['message'] as String? ?? 'Contribution request failed',
      );
    return body;
  }
}
