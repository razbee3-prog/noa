import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/chat_service.dart';
import '../theme/noa_theme.dart';
import 'connect_bank_screen.dart';
import 'privacy_rights_screen.dart';

class SettingsScreen extends StatelessWidget {
  final String sessionId;
  final VoidCallback? onDataCleared;
  final VoidCallback? onSignOut;

  const SettingsScreen({
    super.key,
    required this.sessionId,
    this.onDataCleared,
    this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NoaColors.surfaceMuted,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          tooltip: 'Back',
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: NoaSpacing.md),
        children: [
          // About section
          _buildSectionHeader('About'),
          _buildCard([
            _buildTile(
              icon: Icons.info_outline_rounded,
              iconColor: NoaColors.primary,
              title: 'About Noa',
              subtitle: 'AI financial wellness assistant',
              onTap: () => _showAbout(context),
            ),
            _buildDivider(),
            _buildTile(
              icon: Icons.description_outlined,
              iconColor: NoaColors.primary,
              title: 'Financial Disclaimer',
              onTap: () => _showDisclaimer(context),
            ),
          ]),

          const SizedBox(height: NoaSpacing.md),

          // Connections section
          _buildSectionHeader('Connections'),
          _buildCard([
            _buildTile(
              icon: Icons.account_balance_outlined,
              iconColor: NoaColors.primary,
              title: 'Linked Accounts',
              subtitle: 'Connect your bank to power Noa\'s insights',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ConnectBankScreen(sessionId: sessionId),
                ),
              ),
            ),
          ]),

          const SizedBox(height: NoaSpacing.md),

          // Privacy section
          _buildSectionHeader('Privacy & Data'),
          _buildCard([
            _buildTile(
              icon: Icons.verified_user_outlined,
              iconColor: NoaColors.primary,
              title: 'Your Privacy Rights',
              subtitle: 'Access, correct, or delete your data',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PrivacyRightsScreen(),
                ),
              ),
            ),
            _buildDivider(),
            _buildTile(
              icon: Icons.shield_outlined,
              iconColor: NoaColors.success,
              title: 'Privacy Policy',
              onTap: () => _showPrivacyPolicy(context),
            ),
            _buildDivider(),
            _buildTile(
              icon: Icons.delete_outline_rounded,
              iconColor: NoaColors.error,
              title: 'Clear Chat History',
              subtitle: 'Delete all conversations from this device',
              onTap: () => _confirmClearData(context),
            ),
            _buildDivider(),
            _buildTile(
              icon: Icons.person_remove_outlined,
              iconColor: NoaColors.error,
              title: 'Delete Account & Data',
              subtitle: 'Permanently remove all your data',
              onTap: () => _confirmDeleteAccount(context),
            ),
          ]),

          const SizedBox(height: NoaSpacing.md),

          // Account section — only when sign-out callback is wired
          if (onSignOut != null) ...[
            _buildSectionHeader('Account'),
            _buildCard([
              _buildTile(
                icon: Icons.logout_rounded,
                iconColor: NoaColors.textSecondary,
                title: 'Sign Out',
                subtitle: 'You\'ll be asked to sign in again',
                onTap: () => _confirmSignOut(context),
              ),
            ]),
            const SizedBox(height: NoaSpacing.md),
          ],

          // Support section
          _buildSectionHeader('Support'),
          _buildCard([
            _buildTile(
              icon: Icons.help_outline_rounded,
              iconColor: NoaColors.info,
              title: 'Help & Support',
              onTap: () => _showHelpSupport(context),
            ),
            _buildDivider(),
            _buildTile(
              icon: Icons.mail_outline_rounded,
              iconColor: NoaColors.info,
              title: 'Contact Us',
              subtitle: 'razbee3@gmail.com',
              onTap: () => _openUrl('mailto:razbee3@gmail.com'),
            ),
          ]),

          const SizedBox(height: NoaSpacing.md),

          // App info
          Center(
            child: Padding(
              padding: const EdgeInsets.all(NoaSpacing.md),
              child: Text(
                'Noa v1.0.0',
                style: NoaTypography.caption.copyWith(
                  color: NoaColors.disabled,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(NoaSpacing.lg, 0, NoaSpacing.lg, NoaSpacing.sm),
      child: Text(
        title,
        style: NoaTypography.caption.copyWith(
          fontWeight: FontWeight.w600,
          color: NoaColors.textTertiary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: NoaSpacing.md),
      decoration: BoxDecoration(
        color: NoaColors.background,
        borderRadius: NoaRadius.mdAll,
        border: Border.all(color: NoaColors.borderLight),
        boxShadow: NoaShadows.card,
      ),
      child: ClipRRect(
        borderRadius: NoaRadius.mdAll,
        child: Column(children: children),
      ),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.1),
          borderRadius: NoaRadius.smAll,
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: NoaTypography.body.copyWith(fontWeight: FontWeight.w500),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: NoaTypography.caption,
            )
          : null,
      trailing: const Icon(Icons.chevron_right, color: NoaColors.disabled, size: 20),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: NoaSpacing.md,
        vertical: 2,
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 1, indent: 68);
  }

  void _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: NoaRadius.mdAll),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: NoaColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                child: Text('N',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16)),
              ),
            ),
            const SizedBox(width: NoaSpacing.md * 0.75),
            Text('Noa', style: NoaTypography.title.copyWith(fontSize: 18)),
          ],
        ),
        content: Text(
          'Noa is your AI-powered financial wellness assistant. '
          'Noa helps you understand your paycheck, explore your benefits, spot savings '
          'opportunities, and navigate career growth — all through natural conversation.\n\n'
          'Noa uses advanced AI to process your questions but is not a substitute for '
          'professional financial, tax, or legal advice.\n\n'
          'Version 1.0.0',
          style: NoaTypography.caption.copyWith(
            fontSize: 14,
            height: 1.5,
            color: NoaColors.textBody,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK', style: TextStyle(color: NoaColors.primary)),
          ),
        ],
      ),
    );
  }

  void _showDisclaimer(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: NoaRadius.mdAll),
        title: Row(
          children: [
            const Icon(Icons.info_outline_rounded, color: NoaColors.warning),
            const SizedBox(width: NoaSpacing.md * 0.75),
            Text('Financial Disclaimer', style: NoaTypography.title.copyWith(fontSize: 18)),
          ],
        ),
        content: Text(
          'Noa provides general financial wellness information and education only.\n\n'
          'Noa is NOT:\n'
          '• A licensed financial advisor\n'
          '• A tax professional\n'
          '• A legal counsel\n'
          '• A substitute for professional advice\n\n'
          'Do not make financial decisions based solely on Noa\'s responses. '
          'For investment decisions, tax strategies, retirement planning, or legal '
          'matters, please consult a qualified professional.\n\n'
          'Noa\'s responses are generated by AI and may contain inaccuracies. '
          'Always verify important financial information with authoritative sources.',
          style: NoaTypography.caption.copyWith(
            fontSize: 14,
            height: 1.5,
            color: NoaColors.textBody,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('I Understand',
                style: TextStyle(color: NoaColors.primary)),
          ),
        ],
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: NoaRadius.mdAll),
        title: const Text('Sign Out?'),
        content: Text(
          'You\'ll need to sign in again with Apple to use Noa. Your chat history and connected accounts stay on this device.',
          style: NoaTypography.caption.copyWith(
            fontSize: 14,
            height: 1.5,
            color: NoaColors.textBody,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: NoaColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              // Pop back to chat, then trigger sign out at the root.
              Navigator.of(context).popUntil((route) => route.isFirst);
              onSignOut?.call();
            },
            child: const Text('Sign Out',
                style: TextStyle(color: NoaColors.error)),
          ),
        ],
      ),
    );
  }

  void _confirmClearData(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: NoaRadius.mdAll),
        title: const Text('Clear Chat History?'),
        content: Text(
          'This will permanently delete all your conversations. This action cannot be undone.',
          style: NoaTypography.caption.copyWith(
            fontSize: 14,
            height: 1.5,
            color: NoaColors.textBody,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child:
                const Text('Cancel', style: TextStyle(color: NoaColors.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Clearing chat history...')),
              );
              final service = ChatService();
              await service.deleteAllChats(sessionId);
              final prefs = await SharedPreferences.getInstance();
              final newSid = service.generateSessionId();
              await prefs.setString('session_id', newSid);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Chat history cleared')),
                );
                onDataCleared?.call();
              }
            },
            child: const Text('Clear',
                style: TextStyle(color: NoaColors.error)),
          ),
        ],
      ),
    );
  }

  void _showHelpSupport(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: NoaRadius.mdAll),
        title: Row(
          children: [
            const Icon(Icons.help_outline_rounded, color: NoaColors.info),
            const SizedBox(width: NoaSpacing.md * 0.75),
            Text('Help & Support', style: NoaTypography.title.copyWith(fontSize: 18)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Need help with Noa? Here are some tips:\n',
              style: NoaTypography.caption.copyWith(
                fontSize: 14,
                height: 1.5,
                color: NoaColors.textBody,
              ),
            ),
            Text(
              '• Ask Noa about your paycheck, benefits, spending, or career\n'
              '• Tap the + button to start a fresh conversation\n'
              '• Use the menu icon to access past chats\n'
              '• Tap the stop button to cancel a response\n\n'
              'For bugs, feedback, or questions, contact us:',
              style: NoaTypography.caption.copyWith(
                fontSize: 14,
                height: 1.5,
                color: NoaColors.textBody,
              ),
            ),
            const SizedBox(height: NoaSpacing.sm),
            GestureDetector(
              onTap: () => _openUrl('mailto:razbee3@gmail.com'),
              child: const Text(
                'razbee3@gmail.com',
                style: TextStyle(
                  fontSize: 14,
                  color: NoaColors.primary,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK', style: TextStyle(color: NoaColors.primary)),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: NoaRadius.mdAll),
        title: Row(
          children: [
            const Icon(Icons.shield_rounded, color: NoaColors.success),
            const SizedBox(width: NoaSpacing.md * 0.75),
            Expanded(
              child: Text('Privacy Policy', style: NoaTypography.title.copyWith(fontSize: 18)),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _privacySection('Last updated', 'April 5, 2026'),
                _privacySection('What We Collect',
                    '• Chat messages you send to Noa\n'
                    '• Session identifiers (anonymous)\n'
                    '• Feedback you provide (thumbs up/down)\n'
                    '• Basic usage analytics (message counts)'),
                _privacySection('How We Process Your Data',
                    'Your messages are sent to Anthropic (Claude AI) for processing. '
                    'Anthropic processes your messages to generate responses and does not use '
                    'your data to train AI models. We do not store your financial credentials.'),
                _privacySection('Data Storage',
                    'Chat history is stored on secure cloud servers (Upstash Redis). '
                    'Session data is stored locally on your device.'),
                _privacySection('Third-Party Services',
                    '• Anthropic (Claude) — AI response generation\n'
                    '• Vercel — Application hosting\n'
                    '• Upstash — Chat data storage'),
                _privacySection('Your Rights',
                    '• Access your data at any time through your chat history\n'
                    '• Delete all your data via Settings > Delete Account & Data\n'
                    '• Clear chat history via Settings > Clear Chat History\n'
                    '• Contact us to request a full data export'),
                _privacySection('Data Retention',
                    'Chat data is retained for 90 days after your last activity. '
                    'Deleted data is permanently removed within 30 days.'),
                _privacySection('Contact',
                    'For privacy questions or data requests:\nrazbee3@gmail.com'),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close', style: TextStyle(color: NoaColors.primary)),
          ),
        ],
      ),
    );
  }

  static Widget _privacySection(String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: NoaSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: NoaTypography.caption.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: NoaColors.textPrimary,
            ),
          ),
          const SizedBox(height: NoaSpacing.xs),
          Text(
            body,
            style: NoaTypography.caption.copyWith(
              height: 1.5,
              color: NoaColors.textBody,
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAccount(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: NoaRadius.mdAll),
        title: const Text('Delete Account & Data?'),
        content: Text(
          'This will permanently delete your account and all associated data including:\n\n'
          '• All chat conversations\n'
          '• Saved preferences\n'
          '• Session data\n\n'
          'This action cannot be undone.',
          style: NoaTypography.caption.copyWith(
            fontSize: 14,
            height: 1.5,
            color: NoaColors.textBody,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child:
                const Text('Cancel', style: TextStyle(color: NoaColors.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Deleting all data...')),
              );
              final service = ChatService();
              await service.deleteAllChats(sessionId);
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Account and data deleted')),
                );
                onDataCleared?.call();
              }
            },
            child: const Text('Delete Everything',
                style: TextStyle(
                    color: NoaColors.error, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
