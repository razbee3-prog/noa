class Message {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  bool isStreaming;

  Message({
    required this.id,
    required this.text,
    required this.isUser,
    DateTime? timestamp,
    this.isStreaming = false,
  }) : timestamp = timestamp ?? DateTime.now();

  Message copyWith({String? text, bool? isStreaming}) {
    return Message(
      id: id,
      text: text ?? this.text,
      isUser: isUser,
      timestamp: timestamp,
      isStreaming: isStreaming ?? this.isStreaming,
    );
  }
}
