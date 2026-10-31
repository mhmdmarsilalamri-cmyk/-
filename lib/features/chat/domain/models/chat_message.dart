import 'package:equatable/equatable.dart';

enum ChatMessageType { text, image, voice, location }

class ChatMessage extends Equatable {
  ChatMessage({
    required this.id,
    required this.orderId,
    required this.senderId,
    required this.type,
    required this.sentAt,
    this.body,
    List<String> attachmentUrls = const [],
  }) : attachmentUrls = List.unmodifiable(attachmentUrls);

  final String id;
  final String orderId;
  final String senderId;
  final ChatMessageType type;
  final DateTime sentAt;
  final String? body;
  final List<String> attachmentUrls;

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    id: json['id'] as String,
    orderId: json['orderId'] as String,
    senderId: json['senderId'] as String,
    type: ChatMessageType.values.byName(json['type'] as String),
    sentAt: DateTime.parse(json['sentAt'] as String),
    body: json['body'] as String?,
    attachmentUrls: List<String>.from(
      json['attachmentUrls'] as List? ?? const [],
    ),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'orderId': orderId,
    'senderId': senderId,
    'type': type.name,
    'sentAt': sentAt.toIso8601String(),
    'body': body,
    'attachmentUrls': attachmentUrls,
  };

  @override
  List<Object?> get props => [
    id,
    orderId,
    senderId,
    type,
    sentAt,
    body,
    attachmentUrls,
  ];
}
