import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

const String _baseUrl = 'https://adp-plus-review.vercel.app';

class PlaidAccount {
  final String name;
  final String? mask;
  final String? type;
  final String? subtype;
  final double? balance;
  final String? currency;

  PlaidAccount({
    required this.name,
    this.mask,
    this.type,
    this.subtype,
    this.balance,
    this.currency,
  });

  factory PlaidAccount.fromJson(Map<String, dynamic> j) => PlaidAccount(
        name: j['name'] as String? ?? 'Unknown account',
        mask: j['mask'] as String?,
        type: j['type'] as String?,
        subtype: j['subtype'] as String?,
        balance: (j['balance'] as num?)?.toDouble(),
        currency: j['currency'] as String?,
      );
}

class PlaidConnectionState {
  final bool connected;
  final String? institution;
  final List<PlaidAccount> accounts;
  final int? connectedAt;

  PlaidConnectionState({
    required this.connected,
    this.institution,
    this.accounts = const [],
    this.connectedAt,
  });
}

class PlaidService {
  /// Asks the backend for a Plaid link_token to open Link with.
  Future<String> createLinkToken(String sessionId) async {
    final res = await http.post(
      Uri.parse('$_baseUrl/api/plaid-link'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({'sid': sessionId}),
    );
    if (res.statusCode != 200) {
      throw Exception('Failed to create link token: ${res.statusCode} ${res.body}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final token = data['link_token'] as String?;
    if (token == null) throw Exception('No link_token in response');
    return token;
  }

  /// Exchanges a public_token for an access_token (server-side stores it).
  /// [institution] is optional metadata returned from Plaid Link onSuccess.
  Future<void> exchangePublicToken({
    required String sessionId,
    required String publicToken,
    Map<String, dynamic>? institution,
  }) async {
    final res = await http.post(
      Uri.parse('$_baseUrl/api/plaid-exchange'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({
        'sid': sessionId,
        'public_token': publicToken,
        if (institution != null) 'institution': institution,
      }),
    );
    if (res.statusCode != 200) {
      throw Exception('Token exchange failed: ${res.statusCode} ${res.body}');
    }
  }

  /// Fetches connected accounts for the session. Returns a connected=false state if none.
  Future<PlaidConnectionState> getAccounts(String sessionId) async {
    final res = await http.get(
      Uri.parse('$_baseUrl/api/plaid-accounts?sid=$sessionId'),
    );
    if (res.statusCode != 200) {
      // Treat any error as "not connected" for UI purposes.
      return PlaidConnectionState(connected: false);
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final connected = data['connected'] == true;
    final accounts = ((data['accounts'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(PlaidAccount.fromJson)
        .toList();
    return PlaidConnectionState(
      connected: connected,
      institution: data['institution'] as String?,
      accounts: accounts,
      connectedAt: data['connected_at'] as int?,
    );
  }

  /// Disconnects the user's Plaid Item: revokes server-side and clears Redis.
  Future<void> disconnect(String sessionId) async {
    final res = await http.post(
      Uri.parse('$_baseUrl/api/plaid-disconnect'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({'sid': sessionId}),
    );
    if (res.statusCode != 200) {
      throw Exception('Disconnect failed: ${res.statusCode} ${res.body}');
    }
  }
}
