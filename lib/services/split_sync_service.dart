// همگام‌سازی دنگ مشترک با سرویس لینک
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/split_bill.dart';
import '../utils/jalali.dart';

/// آدرس سرویس لینک دنگ
///
/// با `--dart-define=DONGI_API=https://...` می‌شود عوضش کرد.
const String dongiApiBase = String.fromEnvironment(
  'DONGI_API',
  defaultValue: 'https://dongi-bill-links-vuegbf-preview.freebuff.site',
);

/// خطای شبکه یا پاسخ نامعتبر سرویس
class SplitSyncException implements Exception {
  const SplitSyncException(this.message);

  final String message;

  @override
  String toString() => 'SplitSyncException: $message';
}

class SplitSyncService {
  const SplitSyncService();

  static const Duration _timeout = Duration(seconds: 20);
  static const Map<String, String> _jsonHeaders = <String, String>{
    'content-type': 'application/json; charset=utf-8',
  };

  /// لینک قابل فرستادن برای اعضای دنگ
  String linkFor(String token) => '$dongiApiBase/b/$token';

  /// ساختن لینک تازه روی سرور؛ کد لینک برمی‌گردد
  Future<String> publish(SplitBill bill) async {
    final Map<String, dynamic> data = await _send(
      'POST',
      '/api/bills',
      _payload(bill),
    );
    final String? token = data['token'] as String?;
    if (token == null || token.isEmpty) {
      throw const SplitSyncException('token missing');
    }
    return token;
  }

  /// خواندن وضعیت پرداخت‌ها از سرور
  Future<List<SplitParticipant>> fetchParticipants(String token) async =>
      _participantsOf(await _send('GET', '/api/bills/$token'));

  /// ثبت تیک یا شماره پیگیری یک نفر
  Future<List<SplitParticipant>> updateParticipant(
    String token,
    String participantId, {
    bool? paid,
    String? tracking,
    bool trackingChanged = false,
  }) async {
    final Map<String, dynamic> body = <String, dynamic>{
      'participantId': participantId,
      if (paid != null) 'paid': paid,
      if (trackingChanged) 'tracking': tracking,
    };
    return _participantsOf(await _send('PATCH', '/api/bills/$token', body));
  }

  Map<String, dynamic> _payload(SplitBill bill) => <String, dynamic>{
        'title': bill.title,
        'total': bill.total,
        'date': bill.date.toIso8601String(),
        'dateLabel': JalaliDate.fromDateTime(bill.date).longFormatted,
        'participants': <Map<String, dynamic>>[
          for (final SplitParticipant participant in bill.participants)
            <String, dynamic>{
              'id': participant.id,
              'name': participant.name,
              'share': participant.share,
              'paid': participant.paid,
              'tracking': participant.trackingNo,
            },
        ],
      };

  List<SplitParticipant> _participantsOf(Map<String, dynamic> data) {
    final Object? bill = data['bill'] ?? data;
    final Object? list =
        bill is Map<String, dynamic> ? bill['participants'] : null;
    if (list is! List<dynamic>) {
      throw const SplitSyncException('participants missing');
    }
    return <SplitParticipant>[
      for (final dynamic item in list)
        SplitParticipant.fromJson(item as Map<String, dynamic>),
    ];
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final Uri uri = Uri.parse('$dongiApiBase$path');
    try {
      final http.Response response = switch (method) {
        'POST' => await http
            .post(uri, headers: _jsonHeaders, body: jsonEncode(body))
            .timeout(_timeout),
        'PATCH' => await http
            .patch(uri, headers: _jsonHeaders, body: jsonEncode(body))
            .timeout(_timeout),
        _ => await http.get(uri).timeout(_timeout),
      };

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw SplitSyncException('HTTP ${response.statusCode}');
      }

      final Object? decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const SplitSyncException('bad response');
      }
      return decoded;
    } on SplitSyncException {
      rethrow;
    } on TimeoutException {
      throw const SplitSyncException('timeout');
    } catch (error) {
      throw SplitSyncException('$error');
    }
  }
}
