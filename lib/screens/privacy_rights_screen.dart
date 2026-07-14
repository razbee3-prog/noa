import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/noa_theme.dart';

/// Individual Rights Request (IRR) flow — Option 1 "Quick Form"
///
/// Flow: Rights list → Right detail → Identity verification → Submitted
///
/// Covers GDPR Art. 15/16/17 and CCPA/CPRA data subject rights.
/// SLA: 7 business days. Follow-up via email.
class PrivacyRightsScreen extends StatefulWidget {
  const PrivacyRightsScreen({super.key});

  @override
  State<PrivacyRightsScreen> createState() => _PrivacyRightsScreenState();
}

enum _RightType { access, correct, delete }

extension on _RightType {
  String get title => switch (this) {
        _RightType.access => 'Access my data',
        _RightType.correct => 'Correct my data',
        _RightType.delete => 'Delete my data',
      };

  String get shortDesc => switch (this) {
        _RightType.access =>
          'Get a copy of the personal data Noa has about you.',
        _RightType.correct => 'Fix data that is inaccurate or incomplete.',
        _RightType.delete =>
          'Permanently erase your account and all associated data.',
      };

  String get longDesc => switch (this) {
        _RightType.access =>
          'You have the right to request a copy of the personal data we hold about you, '
              'including your chat history, feedback, and session activity. We\'ll prepare '
              'a machine-readable export and email it to you.',
        _RightType.correct =>
          'If any information Noa holds about you is inaccurate or out of date, you can '
              'request a correction. Tell us what should be changed and we\'ll update it '
              'or explain why we can\'t.',
        _RightType.delete =>
          'You can ask us to permanently delete your account and all associated data — '
              'chat history, preferences, and session data. Once processed, this action '
              'cannot be undone.',
      };

  IconData get icon => switch (this) {
        _RightType.access => Icons.download_outlined,
        _RightType.correct => Icons.edit_outlined,
        _RightType.delete => Icons.delete_forever_outlined,
      };

  Color get color => switch (this) {
        _RightType.access => NoaColors.info,
        _RightType.correct => NoaColors.warning,
        _RightType.delete => NoaColors.error,
      };
}

class _PrivacyRightsScreenState extends State<PrivacyRightsScreen> {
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
        title: const Text('Your Privacy Rights'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(NoaSpacing.md),
        children: [
          // Intro
          Padding(
            padding: const EdgeInsets.only(
              left: NoaSpacing.xs,
              right: NoaSpacing.xs,
              bottom: NoaSpacing.md,
            ),
            child: Text(
              'You have the right to access, correct, or delete the personal data '
              'Noa holds about you. Choose an option below to submit a request.',
              style: NoaTypography.caption.copyWith(
                fontSize: 14,
                height: 1.5,
                color: NoaColors.textBody,
              ),
            ),
          ),

          // Rights cards
          _rightCard(_RightType.access),
          const SizedBox(height: NoaSpacing.sm),
          _rightCard(_RightType.correct),
          const SizedBox(height: NoaSpacing.sm),
          _rightCard(_RightType.delete),

          const SizedBox(height: NoaSpacing.lg),

          // SLA footer
          Container(
            padding: const EdgeInsets.all(NoaSpacing.md),
            decoration: BoxDecoration(
              color: NoaColors.primarySurface,
              borderRadius: NoaRadius.mdAll,
            ),
            child: Row(
              children: [
                const Icon(Icons.schedule_rounded,
                    color: NoaColors.primary, size: 20),
                const SizedBox(width: NoaSpacing.sm),
                Expanded(
                  child: Text(
                    'We respond to all privacy requests within 7 business days '
                    'via email.',
                    style: NoaTypography.caption.copyWith(
                      fontSize: 13,
                      height: 1.4,
                      color: NoaColors.textBody,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rightCard(_RightType right) {
    return Material(
      color: NoaColors.background,
      borderRadius: NoaRadius.mdAll,
      child: InkWell(
        borderRadius: NoaRadius.mdAll,
        onTap: () => _openRightDetail(right),
        child: Container(
          padding: const EdgeInsets.all(NoaSpacing.md),
          decoration: BoxDecoration(
            borderRadius: NoaRadius.mdAll,
            border: Border.all(color: NoaColors.borderLight),
            boxShadow: NoaShadows.card,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: right.color.withValues(alpha: 0.1),
                  borderRadius: NoaRadius.smAll,
                ),
                child: Icon(right.icon, color: right.color, size: 22),
              ),
              const SizedBox(width: NoaSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      right.title,
                      style: NoaTypography.body
                          .copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      right.shortDesc,
                      style: NoaTypography.caption,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right,
                  color: NoaColors.disabled, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _openRightDetail(_RightType right) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _RightDetailScreen(right: right),
      ),
    );
  }
}

// ─── Detail screen ────────────────────────────────────────────────────────────
class _RightDetailScreen extends StatelessWidget {
  final _RightType right;

  const _RightDetailScreen({required this.right});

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
        title: Text(right.title),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(NoaSpacing.md),
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: right.color.withValues(alpha: 0.1),
                    borderRadius: NoaRadius.mdAll,
                  ),
                  child: Icon(right.icon, color: right.color, size: 28),
                ),
                const SizedBox(height: NoaSpacing.lg),
                Text(right.title, style: NoaTypography.heading),
                const SizedBox(height: NoaSpacing.sm),
                Text(
                  right.longDesc,
                  style: NoaTypography.body.copyWith(
                    color: NoaColors.textBody,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: NoaSpacing.lg),

                // What happens next
                _infoBlock(
                  icon: Icons.verified_user_outlined,
                  title: 'Identity verification',
                  body:
                      'To protect your data, we\'ll ask you to verify your identity on '
                      'the next screen before submitting your request.',
                ),
                const SizedBox(height: NoaSpacing.sm),
                _infoBlock(
                  icon: Icons.schedule_rounded,
                  title: 'Response time',
                  body:
                      'We\'ll respond within 7 business days via email with the outcome '
                      'of your request.',
                ),
                const SizedBox(height: NoaSpacing.sm),
                _infoBlock(
                  icon: Icons.mail_outline_rounded,
                  title: 'How we follow up',
                  body:
                      'All communication about your request will be sent to the email '
                      'address you provide.',
                ),
              ],
            ),
          ),

          // Continue button
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(NoaSpacing.md),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => _VerificationScreen(right: right),
                      ),
                    );
                  },
                  child: const Text('Continue'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoBlock({
    required IconData icon,
    required String title,
    required String body,
  }) {
    return Container(
      padding: const EdgeInsets.all(NoaSpacing.md),
      decoration: BoxDecoration(
        color: NoaColors.background,
        borderRadius: NoaRadius.mdAll,
        border: Border.all(color: NoaColors.borderLight),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: NoaColors.primary, size: 20),
          const SizedBox(width: NoaSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: NoaTypography.body
                      .copyWith(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: NoaTypography.caption.copyWith(
                    fontSize: 13,
                    height: 1.45,
                    color: NoaColors.textBody,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Verification screen ─────────────────────────────────────────────────────
class _VerificationScreen extends StatefulWidget {
  final _RightType right;

  const _VerificationScreen({required this.right});

  @override
  State<_VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<_VerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ssnController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _dob;
  bool _submitting = false;

  @override
  void dispose() {
    _ssnController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 30, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: 'Select date of birth',
    );
    if (picked != null) {
      setState(() => _dob = picked);
    }
  }

  String _formatDob(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  void _submit() async {
    if (_dob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your date of birth')),
      );
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);

    // Simulate network delay. Real impl would POST to /api/privacy-request.
    await Future.delayed(const Duration(milliseconds: 700));

    if (!mounted) return;

    // Generate reference ID: IRR-YYYYMMDD-XXXX
    final now = DateTime.now();
    final refId =
        'IRR-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-'
        '${now.millisecondsSinceEpoch.toString().substring(8)}';

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => _SubmittedScreen(
          right: widget.right,
          referenceId: refId,
        ),
      ),
    );
  }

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
        title: const Text('Verify your identity'),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(NoaSpacing.md),
                children: [
                  Container(
                    padding: const EdgeInsets.all(NoaSpacing.md),
                    decoration: BoxDecoration(
                      color: NoaColors.warningSurface,
                      borderRadius: NoaRadius.mdAll,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.lock_outline_rounded,
                            color: NoaColors.warning, size: 20),
                        const SizedBox(width: NoaSpacing.sm),
                        Expanded(
                          child: Text(
                            'To protect your data, we need to confirm it\'s you. '
                            'This information is used only for verification and is '
                            'not stored.',
                            style: NoaTypography.caption.copyWith(
                              fontSize: 13,
                              height: 1.45,
                              color: NoaColors.textBody,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: NoaSpacing.lg),

                  // DOB
                  _fieldLabel('Date of birth'),
                  GestureDetector(
                    onTap: _pickDob,
                    child: AbsorbPointer(
                      child: TextFormField(
                        readOnly: true,
                        controller: TextEditingController(
                          text: _dob == null ? '' : _formatDob(_dob!),
                        ),
                        decoration: _fieldDecoration(
                          hint: 'Select date',
                          suffix: const Icon(Icons.calendar_today_rounded,
                              size: 18, color: NoaColors.textTertiary),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: NoaSpacing.md),

                  // SSN
                  _fieldLabel('Last 4 digits of SSN'),
                  TextFormField(
                    controller: _ssnController,
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    maxLength: 4,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                    ],
                    decoration: _fieldDecoration(
                      hint: '••••',
                      counter: const SizedBox.shrink(),
                    ),
                    validator: (v) {
                      if (v == null || v.length != 4) {
                        return 'Enter the last 4 digits of your SSN';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: NoaSpacing.md),

                  // Follow-up note (email on file from Apple Sign-In)
                  Container(
                    padding: const EdgeInsets.all(NoaSpacing.md),
                    decoration: BoxDecoration(
                      color: NoaColors.primarySurface,
                      borderRadius: NoaRadius.mdAll,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.mail_outline_rounded,
                            color: NoaColors.primary, size: 20),
                        const SizedBox(width: NoaSpacing.sm),
                        Expanded(
                          child: Text(
                            'We\'ll reach out to you via the email on your account.',
                            style: NoaTypography.caption.copyWith(
                              fontSize: 13,
                              height: 1.45,
                              color: NoaColors.textBody,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Optional notes (shown for correction requests)
                  if (widget.right == _RightType.correct) ...[
                    const SizedBox(height: NoaSpacing.md),
                    _fieldLabel('What should be corrected?'),
                    TextFormField(
                      controller: _notesController,
                      maxLines: 4,
                      decoration: _fieldDecoration(
                        hint:
                            'Describe what information is inaccurate and what it should say...',
                      ),
                      validator: (v) {
                        if (widget.right == _RightType.correct &&
                            (v == null || v.trim().isEmpty)) {
                          return 'Please describe the correction';
                        }
                        return null;
                      },
                    ),
                  ],

                  const SizedBox(height: NoaSpacing.lg),

                  // SLA note
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline_rounded,
                          size: 16, color: NoaColors.textTertiary),
                      const SizedBox(width: NoaSpacing.xs),
                      Expanded(
                        child: Text(
                          'By submitting, you confirm the information above is accurate. '
                          'We\'ll respond within 7 business days via email.',
                          style: NoaTypography.caption.copyWith(
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Submit button
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(NoaSpacing.md),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _submitting ? null : _submit,
                    child: _submitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor:
                                  AlwaysStoppedAnimation(Colors.white),
                            ),
                          )
                        : const Text('Submit Request'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(
          left: NoaSpacing.xs, bottom: NoaSpacing.xs),
      child: Text(
        text,
        style: NoaTypography.caption.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: NoaColors.textPrimary,
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String hint,
    Widget? suffix,
    Widget? counter,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: NoaColors.textTertiary),
      filled: true,
      fillColor: NoaColors.background,
      suffixIcon: suffix,
      counter: counter,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: NoaSpacing.md,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: NoaRadius.mdAll,
        borderSide: const BorderSide(color: NoaColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: NoaRadius.mdAll,
        borderSide: const BorderSide(color: NoaColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: NoaRadius.mdAll,
        borderSide: const BorderSide(color: NoaColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: NoaRadius.mdAll,
        borderSide: const BorderSide(color: NoaColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: NoaRadius.mdAll,
        borderSide: const BorderSide(color: NoaColors.error, width: 1.5),
      ),
    );
  }
}

// ─── Submitted confirmation screen ───────────────────────────────────────────
class _SubmittedScreen extends StatefulWidget {
  final _RightType right;
  final String referenceId;

  const _SubmittedScreen({
    required this.right,
    required this.referenceId,
  });

  @override
  State<_SubmittedScreen> createState() => _SubmittedScreenState();
}

class _SubmittedScreenState extends State<_SubmittedScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        // Pop all the way back to Settings
        Navigator.of(context).popUntil((route) => route.isFirst || route.settings.name == '/settings');
      },
      child: Scaffold(
        backgroundColor: NoaColors.surfaceMuted,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(NoaSpacing.lg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Animated checkmark
                        ScaleTransition(
                          scale: _scale,
                          child: Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              color: NoaColors.success.withValues(alpha: 0.12),
                              borderRadius: NoaRadius.fullAll,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              color: NoaColors.success,
                              size: 48,
                            ),
                          ),
                        ),
                        const SizedBox(height: NoaSpacing.lg),
                        FadeTransition(
                          opacity: _fade,
                          child: Column(
                            children: [
                              Text(
                                'Request Submitted',
                                style: NoaTypography.heading,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: NoaSpacing.sm),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: NoaSpacing.md),
                                child: Text(
                                  'Thanks — we\'ve received your request to '
                                  '${widget.right.title.toLowerCase()}.',
                                  textAlign: TextAlign.center,
                                  style: NoaTypography.body.copyWith(
                                    color: NoaColors.textBody,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: NoaSpacing.xl),

                        // Details card
                        FadeTransition(
                          opacity: _fade,
                          child: Container(
                            padding: const EdgeInsets.all(NoaSpacing.md),
                            decoration: BoxDecoration(
                              color: NoaColors.background,
                              borderRadius: NoaRadius.mdAll,
                              border:
                                  Border.all(color: NoaColors.borderLight),
                              boxShadow: NoaShadows.card,
                            ),
                            child: Column(
                              children: [
                                _detailRow(
                                  icon: Icons.tag_rounded,
                                  label: 'Reference ID',
                                  value: widget.referenceId,
                                  copyable: true,
                                ),
                                const Divider(height: NoaSpacing.lg),
                                _detailRow(
                                  icon: Icons.schedule_rounded,
                                  label: 'Response within',
                                  value: '7 business days',
                                ),
                                const Divider(height: NoaSpacing.lg),
                                _detailRow(
                                  icon: Icons.mail_outline_rounded,
                                  label: 'Follow-up via',
                                  value: 'Email on file',
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: NoaSpacing.md),
                        FadeTransition(
                          opacity: _fade,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: NoaSpacing.sm),
                            child: Text(
                              'Keep your reference ID for your records. If you need to '
                              'follow up, reply to the confirmation email we\'ll send shortly.',
                              textAlign: TextAlign.center,
                              style: NoaTypography.caption.copyWith(
                                fontSize: 12,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Done button
              Padding(
                padding: const EdgeInsets.all(NoaSpacing.md),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      // Pop verification + detail + this screen → back to rights list
                      int count = 0;
                      Navigator.of(context).popUntil((_) => count++ >= 3);
                    },
                    child: const Text('Done'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow({
    required IconData icon,
    required String label,
    required String value,
    bool copyable = false,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: NoaColors.textTertiary),
        const SizedBox(width: NoaSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: NoaTypography.caption.copyWith(fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: NoaTypography.body.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        if (copyable)
          IconButton(
            icon: const Icon(Icons.copy_rounded,
                size: 18, color: NoaColors.textTertiary),
            tooltip: 'Copy',
            onPressed: () {
              Clipboard.setData(ClipboardData(text: value));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Reference ID copied'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
      ],
    );
  }
}
