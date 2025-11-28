import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'models.g.dart';

/// Token Model - JWT tokens
@JsonSerializable()
class TokenModel extends Equatable {
  final String access;
  final String refresh;

  const TokenModel({
    required this.access,
    required this.refresh,
  });

  factory TokenModel.fromJson(Map<String, dynamic> json) =>
      _$TokenModelFromJson(json);

  Map<String, dynamic> toJson() => _$TokenModelToJson(this);

  @override
  List<Object?> get props => [access, refresh];
}

/// Token Request Model
@JsonSerializable()
class TokenRequestModel {
  final String username;
  final String password;

  const TokenRequestModel({
    required this.username,
    required this.password,
  });

  factory TokenRequestModel.fromJson(Map<String, dynamic> json) =>
      _$TokenRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$TokenRequestModelToJson(this);
}

/// Refresh Token Request
@JsonSerializable()
class RefreshTokenRequest {
  final String refresh;

  const RefreshTokenRequest({required this.refresh});

  factory RefreshTokenRequest.fromJson(Map<String, dynamic> json) =>
      _$RefreshTokenRequestFromJson(json);

  Map<String, dynamic> toJson() => _$RefreshTokenRequestToJson(this);
}

/// Message Role Enum
enum MessageRole {
  @JsonValue('user')
  user,
  @JsonValue('assistant')
  assistant,
}

/// Chat Message Model
@JsonSerializable()
class ChatMessage extends Equatable {
  final String id;
  final MessageRole role;
  final String content;
  @JsonKey(name: 'file_paths')
  final List<String>? filePaths;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    this.filePaths,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) =>
      _$ChatMessageFromJson(json);

  Map<String, dynamic> toJson() => _$ChatMessageToJson(this);

  bool get isUser => role == MessageRole.user;
  bool get isAssistant => role == MessageRole.assistant;
  bool get hasFiles => filePaths != null && filePaths!.isNotEmpty;

  @override
  List<Object?> get props => [id, role, content, filePaths, createdAt];
}

/// Chat Session List Item (lightweight)
@JsonSerializable()
class ChatSessionListItem extends Equatable {
  final String id;
  final String? title;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;
  @JsonKey(name: 'message_count')
  final int messageCount;

  const ChatSessionListItem({
    required this.id,
    this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.messageCount,
  });

  factory ChatSessionListItem.fromJson(Map<String, dynamic> json) =>
      _$ChatSessionListItemFromJson(json);

  Map<String, dynamic> toJson() => _$ChatSessionListItemToJson(this);

  String get displayTitle => title ?? 'New Chat';

  @override
  List<Object?> get props => [id, title, createdAt, updatedAt, messageCount];
}

/// Chat Session with Messages (full)
@JsonSerializable()
class ChatSession extends Equatable {
  final String id;
  final String? title;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;
  final List<ChatMessage> messages;
  @JsonKey(name: 'message_count')
  final int messageCount;

  const ChatSession({
    required this.id,
    this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.messages,
    required this.messageCount,
  });

  factory ChatSession.fromJson(Map<String, dynamic> json) =>
      _$ChatSessionFromJson(json);

  Map<String, dynamic> toJson() => _$ChatSessionToJson(this);

  String get displayTitle => title ?? 'New Chat';

  ChatSession copyWith({
    String? id,
    String? title,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<ChatMessage>? messages,
    int? messageCount,
  }) {
    return ChatSession(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      messages: messages ?? this.messages,
      messageCount: messageCount ?? this.messageCount,
    );
  }

  @override
  List<Object?> get props =>
      [id, title, createdAt, updatedAt, messages, messageCount];
}

/// Create Session Request
@JsonSerializable()
class CreateSessionRequest {
  final String? title;

  const CreateSessionRequest({this.title});

  factory CreateSessionRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateSessionRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateSessionRequestToJson(this);
}

/// File Info Model
@JsonSerializable()
class FileInfo extends Equatable {
  final String name;
  final String url;
  final String type;
  final int? size;

  const FileInfo({
    required this.name,
    required this.url,
    required this.type,
    this.size,
  });

  factory FileInfo.fromJson(Map<String, dynamic> json) =>
      _$FileInfoFromJson(json);

  Map<String, dynamic> toJson() => _$FileInfoToJson(this);

  bool get isPdf => type.toLowerCase().contains('pdf');
  bool get isCsv => type.toLowerCase().contains('csv');
  bool get isImage =>
      type.toLowerCase().contains('png') ||
      type.toLowerCase().contains('jpg') ||
      type.toLowerCase().contains('jpeg');
  bool get isChart => name.toLowerCase().contains('chart');

  @override
  List<Object?> get props => [name, url, type, size];
}

/// Send Message Request
@JsonSerializable()
class SendMessageRequest {
  final String message;
  @JsonKey(name: 'session_id')
  final String? sessionId;

  const SendMessageRequest({
    required this.message,
    this.sessionId,
  });

  factory SendMessageRequest.fromJson(Map<String, dynamic> json) =>
      _$SendMessageRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SendMessageRequestToJson(this);
}

/// Send Message Response
@JsonSerializable()
class SendMessageResponse extends Equatable {
  final bool success;
  final String response;
  final List<FileInfo>? files;
  @JsonKey(name: 'session_id')
  final String sessionId;
  @JsonKey(name: 'session_title')
  final String sessionTitle;

  const SendMessageResponse({
    required this.success,
    required this.response,
    this.files,
    required this.sessionId,
    required this.sessionTitle,
  });

  factory SendMessageResponse.fromJson(Map<String, dynamic> json) =>
      _$SendMessageResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SendMessageResponseToJson(this);

  bool get hasFiles => files != null && files!.isNotEmpty;

  @override
  List<Object?> get props => [success, response, files, sessionId, sessionTitle];
}

/// Odoo Config Model
@JsonSerializable()
class OdooConfig extends Equatable {
  final int id;
  @JsonKey(name: 'odoo_url')
  final String odooUrl;
  @JsonKey(name: 'odoo_db')
  final String odooDb;
  @JsonKey(name: 'odoo_username')
  final String odooUsername;
  @JsonKey(name: 'is_active')
  final bool isActive;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  const OdooConfig({
    required this.id,
    required this.odooUrl,
    required this.odooDb,
    required this.odooUsername,
    required this.isActive,
    required this.createdAt,
  });

  factory OdooConfig.fromJson(Map<String, dynamic> json) =>
      _$OdooConfigFromJson(json);

  Map<String, dynamic> toJson() => _$OdooConfigToJson(this);

  @override
  List<Object?> get props =>
      [id, odooUrl, odooDb, odooUsername, isActive, createdAt];
}

/// API Error Response
@JsonSerializable()
class ApiError {
  final String? detail;
  final Map<String, dynamic>? errors;

  const ApiError({this.detail, this.errors});

  factory ApiError.fromJson(Map<String, dynamic> json) =>
      _$ApiErrorFromJson(json);

  Map<String, dynamic> toJson() => _$ApiErrorToJson(this);

  String get message => detail ?? 'Unknown error occurred';
}
