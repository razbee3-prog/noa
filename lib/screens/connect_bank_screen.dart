import 'dart:async';
import 'package:flutter/material.dart';
import 'package:plaid_flutter/plaid_flutter.dart';
import '../services/plaid_service.dart';
import '../theme/noa_theme.dart';

/// Screen for connecting/disconnecting a financial account via Plaid.
/// Settings → Linked Accounts entry point.
class ConnectBankScreen extends StatefulWidget {
  final String sessionId;

  const ConnectBankScreen({super.key, required this.sessionId});

  @override
  State<ConnectBankScreen> createState() => _ConnectBankScreenState();
}

class _ConnectBankScreenState extends State<ConnectBankScreen> {
  final _plaid = PlaidService();
  StreamSubscription<LinkSuccess>? _onSuccessSub;
  StreamSubscription<LinkExit>? _onExitSub;

  PlaidConnectionState? _state;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _onSuccessSub = PlaidLink.onSuccess.listen(_handleLinkSuccess);
    _onExitSub = PlaidLink.onExit.listen(_handleLinkExit);
    _refresh();
  }

  @override
  void dispose() {
    _onSuccessSub?.cancel();
    _onExitSub?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() => _error = null);
    try {
      final state = await _plaid.getAccounts(widget.sessionId);
      if (!mounted) return;
      setState(() => _state = state);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Could not load account status. Pull to retry.');
    }
  }

  Future<void> _connect() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final linkToken = await _plaid.createLinkToken(widget.sessionId);
      await PlaidLink.create(
        configuration: LinkTokenConfiguration(token: linkToken),
      );
      await PlaidLink.open();
      // _handleLinkSuccess will fire if the user completes; otherwise _handleLinkExit.
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Could not start the connection flow. Please try again.';
      });
    }
  }

  Future<void> _handleLinkSuccess(LinkSuccess event) async {
    if (!mounted) return;
    setState(() => _busy = true);
    try {
      // Plaid returns institution metadata on success — pass it through for display.
      Map<String, dynamic>? institution;
      try {
        final inst = event.metadata.institution;
        if (inst != null) {
          institution = {
            'name': inst.name,
            'institution_id': inst.id,
          };
        }
      } catch (_) {
        // metadata.institution shape varies across SDK versions; ignore if not parseable.
      }
      await _plaid.exchangePublicToken(
        sessionId: widget.sessionId,
        publicToken: event.publicToken,
        institution: institution,
      );
      await _refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account connected.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Connection succeeded at Plaid but we couldn\'t save it. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _handleLinkExit(LinkExit event) {
    if (!mounted) return;
    setState(() => _busy = false);
  }

  Future<void> _confirmDisconnect() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Disconnect bank?'),
        content: const Text(
          'Noa will stop reading your account data. You can reconnect at any time.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: NoaColors.error),
            child: const Text('Disconnect'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _busy = true);
    try {
      await _plaid.disconnect(widget.sessionId);
      await _refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Disconnected.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Could not disconnect. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NoaColors.surfaceMuted,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Linked Accounts'),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(NoaSpacing.md),
          children: [
            if (_state == null)
              const Padding(
                padding: EdgeInsets.all(NoaSpacing.lg),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_state!.connected)
              _buildConnectedView()
            else
              _buildDisconnectedView(),
            if (_error != null) ...[
              const SizedBox(height: NoaSpacing.md),
              _buildErrorBanner(_error!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDisconnectedView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildIntroCard(),
        const SizedBox(height: NoaSpacing.md),
        _buildPrivacyCard(),
        const SizedBox(height: NoaSpacing.lg),
        FilledButton(
          onPressed: _busy ? null : _connect,
          style: FilledButton.styleFrom(
            backgroundColor: NoaColors.primary,
            padding: const EdgeInsets.symmetric(vertical: NoaSpacing.md),
          ),
          child: _busy
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Text('Connect Your Bank',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        ),
        const SizedBox(height: NoaSpacing.sm),
        Text(
          'Powered by Plaid · Read-only access',
          textAlign: TextAlign.center,
          style: NoaTypography.caption.copyWith(color: NoaColors.textTertiary),
        ),
      ],
    );
  }

  Widget _buildIntroCard() {
    return Container(
      padding: const EdgeInsets.all(NoaSpacing.lg),
      decoration: BoxDecoration(
        color: NoaColors.background,
        borderRadius: NoaRadius.mdAll,
        border: Border.all(color: NoaColors.borderLight),
        boxShadow: NoaShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(NoaSpacing.sm),
                decoration: BoxDecoration(
                  color: NoaColors.primary.withValues(alpha: 0.1),
                  borderRadius: NoaRadius.smAll,
                ),
                child: const Icon(Icons.account_balance_outlined,
                    color: NoaColors.primary, size: 22),
              ),
              const SizedBox(width: NoaSpacing.md),
              Expanded(
                child: Text('Connect your bank',
                    style: NoaTypography.title.copyWith(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: NoaSpacing.md),
          Text(
            'Noa uses your real account data to give you personalized insights — '
            'paycheck breakdowns, spending analysis, savings opportunities. '
            'Without a connected account, Noa can\'t see your numbers.',
            style: NoaTypography.body.copyWith(color: NoaColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyCard() {
    return Container(
      padding: const EdgeInsets.all(NoaSpacing.lg),
      decoration: BoxDecoration(
        color: NoaColors.background,
        borderRadius: NoaRadius.mdAll,
        border: Border.all(color: NoaColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('How your data is handled',
              style: NoaTypography.body.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: NoaSpacing.sm),
          _buildBullet('🔒', 'Plaid handles bank login. Noa never sees your password.'),
          _buildBullet('👀', 'Read-only access. Noa cannot move money or change settings.'),
          _buildBullet('🗑', 'Disconnect anytime. Your data is deleted within 30 days.'),
          _buildBullet('🛡', 'Encrypted in transit (TLS) and at rest.'),
        ],
      ),
    );
  }

  Widget _buildBullet(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: NoaSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji),
          const SizedBox(width: NoaSpacing.sm),
          Expanded(
            child: Text(text,
                style: NoaTypography.caption.copyWith(color: NoaColors.textSecondary)),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectedView() {
    final s = _state!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(NoaSpacing.lg),
          decoration: BoxDecoration(
            color: NoaColors.background,
            borderRadius: NoaRadius.mdAll,
            border: Border.all(color: NoaColors.borderLight),
            boxShadow: NoaShadows.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(NoaSpacing.sm),
                    decoration: BoxDecoration(
                      color: NoaColors.success.withValues(alpha: 0.12),
                      borderRadius: NoaRadius.smAll,
                    ),
                    child: const Icon(Icons.check_circle_outline,
                        color: NoaColors.success, size: 22),
                  ),
                  const SizedBox(width: NoaSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Connected',
                            style: NoaTypography.body.copyWith(fontWeight: FontWeight.w600)),
                        if (s.institution != null)
                          Text(s.institution!,
                              style: NoaTypography.caption
                                  .copyWith(color: NoaColors.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: NoaSpacing.md),
              ...s.accounts.map(_buildAccountTile),
            ],
          ),
        ),
        const SizedBox(height: NoaSpacing.lg),
        OutlinedButton(
          onPressed: _busy ? null : _confirmDisconnect,
          style: OutlinedButton.styleFrom(
            foregroundColor: NoaColors.error,
            side: const BorderSide(color: NoaColors.error),
            padding: const EdgeInsets.symmetric(vertical: NoaSpacing.md),
          ),
          child: _busy
              ? const SizedBox(
                  height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Disconnect'),
        ),
      ],
    );
  }

  Widget _buildAccountTile(PlaidAccount a) {
    final mask = a.mask != null ? ' ••${a.mask}' : '';
    final balance = a.balance != null
        ? '\$${a.balance!.toStringAsFixed(2)}'
        : '—';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NoaSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${a.name}$mask',
                    style: NoaTypography.body.copyWith(fontWeight: FontWeight.w500)),
                if (a.subtype != null)
                  Text(a.subtype!,
                      style: NoaTypography.caption.copyWith(color: NoaColors.textTertiary)),
              ],
            ),
          ),
          Text(balance,
              style: NoaTypography.body.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(String msg) {
    return Container(
      padding: const EdgeInsets.all(NoaSpacing.md),
      decoration: BoxDecoration(
        color: NoaColors.error.withValues(alpha: 0.08),
        borderRadius: NoaRadius.smAll,
        border: Border.all(color: NoaColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: NoaColors.error, size: 18),
          const SizedBox(width: NoaSpacing.sm),
          Expanded(
            child: Text(msg,
                style: NoaTypography.caption.copyWith(color: NoaColors.error)),
          ),
        ],
      ),
    );
  }
}
