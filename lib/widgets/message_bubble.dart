import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../models/message.dart';
import '../theme/noa_theme.dart';

/// Wraps each message in a fade + slide-up animation on first build.
class MessageBubble extends StatefulWidget {
  final Message message;
  final VoidCallback? onThumbsUp;
  final VoidCallback? onThumbsDown;

  const MessageBubble({
    super.key,
    required this.message,
    this.onThumbsUp,
    this.onThumbsDown,
  });

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUser = widget.message.isUser;

    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: NoaSpacing.md,
            vertical: NoaSpacing.xs,
          ),
          child: Row(
            mainAxisAlignment:
                isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isUser) ...[
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: NoaColors.primary,
                    borderRadius: NoaRadius.fullAll,
                  ),
                  child: const Center(
                    child: Text(
                      'N',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: NoaSpacing.sm),
              ],
              Flexible(
                child: Column(
                  crossAxisAlignment:
                      isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isUser ? NoaColors.primary : NoaColors.surface,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(NoaRadius.lg),
                          topRight: const Radius.circular(NoaRadius.lg),
                          bottomLeft: Radius.circular(isUser ? NoaRadius.lg : NoaSpacing.xs),
                          bottomRight: Radius.circular(isUser ? NoaSpacing.xs : NoaRadius.lg),
                        ),
                      ),
                      child: isUser
                          ? Text(
                              widget.message.text,
                              style: NoaTypography.body.copyWith(color: Colors.white),
                            )
                          : widget.message.isStreaming && widget.message.text.isEmpty
                              ? const _TypingIndicator()
                              : MarkdownBody(
                                  data: widget.message.text,
                                  styleSheet: MarkdownStyleSheet(
                                    p: NoaTypography.body,
                                    listBullet: NoaTypography.body,
                                    h2: NoaTypography.title,
                                    h3: const TextStyle(
                                      color: NoaColors.textPrimary,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    blockSpacing: NoaSpacing.sm,
                                    listIndent: NoaSpacing.md,
                                  ),
                                ),
                    ),
                    if (!isUser && !widget.message.isStreaming && widget.message.text.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: NoaSpacing.xs),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _ActionIcon(
                              icon: Icons.thumb_up_outlined,
                              tooltip: 'Helpful',
                              onTap: widget.onThumbsUp,
                            ),
                            const SizedBox(width: NoaSpacing.xs),
                            _ActionIcon(
                              icon: Icons.thumb_down_outlined,
                              tooltip: 'Not helpful',
                              onTap: widget.onThumbsDown,
                            ),
                            const SizedBox(width: NoaSpacing.xs),
                            _ActionIcon(
                              icon: Icons.copy_outlined,
                              tooltip: 'Copy',
                              onTap: () {
                                Clipboard.setData(
                                    ClipboardData(text: widget.message.text));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Copied to clipboard'),
                                    duration: Duration(seconds: 1),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              if (isUser) const SizedBox(width: 40),
            ],
          ),
        ),
      ),
    );
  }
}

/// Action icons with scale-on-tap feedback
class _ActionIcon extends StatefulWidget {
  final IconData icon;
  final String? tooltip;
  final VoidCallback? onTap;

  const _ActionIcon({required this.icon, this.tooltip, this.onTap});

  @override
  State<_ActionIcon> createState() => _ActionIconState();
}

class _ActionIconState extends State<_ActionIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.0,
      upperBound: 1.0,
    );
    _scale = Tween<double>(begin: 1.0, end: 0.8).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _scaleController.forward(),
      onTapUp: (_) {
        _scaleController.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _scaleController.reverse(),
      child: Tooltip(
        message: widget.tooltip ?? '',
        child: ScaleTransition(
          scale: _scale,
          child: Padding(
            padding: const EdgeInsets.all(NoaSpacing.sm),
            child: Icon(widget.icon, size: 16, color: NoaColors.textTertiary),
          ),
        ),
      ),
    );
  }
}

class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final delay = i * 0.2;
            final t = (_controller.value - delay) % 1.0;
            final opacity = (t < 0.5) ? 0.3 + 0.7 * (t * 2) : 1.0 - 0.7 * ((t - 0.5) * 2);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Opacity(
                opacity: opacity.clamp(0.3, 1.0),
                child: Container(
                  width: NoaSpacing.sm,
                  height: NoaSpacing.sm,
                  decoration: BoxDecoration(
                    color: NoaColors.textTertiary,
                    borderRadius: NoaRadius.fullAll,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
