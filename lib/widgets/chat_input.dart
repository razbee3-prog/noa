import 'package:flutter/material.dart';
import '../theme/noa_theme.dart';

class ChatInput extends StatefulWidget {
  final Function(String) onSend;
  final VoidCallback? onStop;
  final bool isStreaming;

  const ChatInput({
    super.key,
    required this.onSend,
    this.onStop,
    this.isStreaming = false,
  });

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput>
    with SingleTickerProviderStateMixin {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  // Scale animation for send/stop button
  late AnimationController _scaleController;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );
  }

  void _handleSend() {
    final text = _controller.text.trim();
    if (text.isEmpty || widget.isStreaming) return;
    widget.onSend(text);
    _controller.clear();
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: NoaSpacing.md,
        right: NoaSpacing.sm,
        top: NoaSpacing.sm,
        bottom: MediaQuery.of(context).padding.bottom + NoaSpacing.sm,
      ),
      decoration: const BoxDecoration(
        color: NoaColors.background,
        border: Border(top: BorderSide(color: NoaColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              label: 'Message input',
              textField: true,
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                enabled: !widget.isStreaming,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.send,
                maxLines: 4,
                minLines: 1,
                style: NoaTypography.body,
                decoration: InputDecoration(
                  hintText: 'Ask Noa anything...',
                  hintStyle: const TextStyle(color: NoaColors.textSecondary),
                  filled: true,
                  fillColor: NoaColors.surfaceMuted,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: NoaSpacing.md,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: NoaRadius.fullAll,
                    borderSide: const BorderSide(color: NoaColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: NoaRadius.fullAll,
                    borderSide: const BorderSide(color: NoaColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: NoaRadius.fullAll,
                    borderSide: const BorderSide(
                      color: NoaColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
                onSubmitted: (_) => _handleSend(),
              ),
            ),
          ),
          const SizedBox(width: NoaSpacing.sm),
          Semantics(
            button: true,
            label: widget.isStreaming ? 'Stop generating' : 'Send message',
            child: GestureDetector(
              onTapDown: (_) => _scaleController.forward(),
              onTapUp: (_) {
                _scaleController.reverse();
                if (widget.isStreaming) {
                  widget.onStop?.call();
                } else {
                  _handleSend();
                }
              },
              onTapCancel: () => _scaleController.reverse(),
              child: ScaleTransition(
                scale: _scaleAnim,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: widget.isStreaming
                        ? NoaColors.error
                        : NoaColors.primary,
                    borderRadius: NoaRadius.fullAll,
                    boxShadow: [
                      BoxShadow(
                        color: (widget.isStreaming
                                ? NoaColors.error
                                : NoaColors.primary)
                            .withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: widget.isStreaming
                        ? const Icon(
                            Icons.stop_rounded,
                            key: ValueKey('stop'),
                            color: Colors.white,
                            size: 22,
                          )
                        : const Icon(
                            Icons.arrow_upward,
                            key: ValueKey('send'),
                            color: Colors.white,
                            size: 20,
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
