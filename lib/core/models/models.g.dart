// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TokenModel _$TokenModelFromJson(Map<String, dynamic> json) => TokenModel(
      access: json['access'] as String,
      refresh: json['refresh'] as String,
    );

Map<String, dynamic> _$TokenModelToJson(TokenModel instance) =>
    <String, dynamic>{
      'access': instance.access,
      'refresh': instance.refresh,
    };

TokenRequestModel _$TokenRequestModelFromJson(Map<String, dynamic> json) =>
    TokenRequestModel(
      username: json['username'] as String,
      password: json['password'] as String,
    );

Map<String, dynamic> _$TokenRequestModelToJson(TokenRequestModel instance) =>
    <String, dynamic>{
      'username': instance.username,
      'password': instance.password,
    };

RefreshTokenRequest _$RefreshTokenRequestFromJson(Map<String, dynamic> json) =>
    RefreshTokenRequest(
      refresh: json['refresh'] as String,
    );

Map<String, dynamic> _$RefreshTokenRequestToJson(
        RefreshTokenRequest instance) =>
    <String, dynamic>{
      'refresh': instance.refresh,
    };

ChatMessage _$ChatMessageFromJson(Map<String, dynamic> json) => ChatMessage(
      id: json['id'] as String,
      role: $enumDecode(_$MessageRoleEnumMap, json['role']),
      content: json['content'] as String,
      filePaths: (json['file_paths'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$ChatMessageToJson(ChatMessage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'role': _$MessageRoleEnumMap[instance.role]!,
      'content': instance.content,
      'file_paths': instance.filePaths,
      'created_at': instance.createdAt.toIso8601String(),
    };

const _$MessageRoleEnumMap = {
  MessageRole.user: 'user',
  MessageRole.assistant: 'assistant',
};

ChatSessionListItem _$ChatSessionListItemFromJson(Map<String, dynamic> json) =>
    ChatSessionListItem(
      id: json['id'] as String,
      title: json['title'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      messageCount: (json['message_count'] as num).toInt(),
    );

Map<String, dynamic> _$ChatSessionListItemToJson(
        ChatSessionListItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'message_count': instance.messageCount,
    };

ChatSession _$ChatSessionFromJson(Map<String, dynamic> json) => ChatSession(
      id: json['id'] as String,
      title: json['title'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      messages: (json['messages'] as List<dynamic>)
          .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
          .toList(),
      messageCount: (json['message_count'] as num).toInt(),
    );

Map<String, dynamic> _$ChatSessionToJson(ChatSession instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'messages': instance.messages,
      'message_count': instance.messageCount,
    };

CreateSessionRequest _$CreateSessionRequestFromJson(
        Map<String, dynamic> json) =>
    CreateSessionRequest(
      title: json['title'] as String?,
    );

Map<String, dynamic> _$CreateSessionRequestToJson(
        CreateSessionRequest instance) =>
    <String, dynamic>{
      'title': instance.title,
    };

FileInfo _$FileInfoFromJson(Map<String, dynamic> json) => FileInfo(
      name: json['name'] as String,
      url: json['url'] as String,
      type: json['type'] as String,
      size: (json['size'] as num?)?.toInt(),
    );

Map<String, dynamic> _$FileInfoToJson(FileInfo instance) => <String, dynamic>{
      'name': instance.name,
      'url': instance.url,
      'type': instance.type,
      'size': instance.size,
    };

SendMessageRequest _$SendMessageRequestFromJson(Map<String, dynamic> json) =>
    SendMessageRequest(
      message: json['message'] as String,
      sessionId: json['session_id'] as String?,
    );

Map<String, dynamic> _$SendMessageRequestToJson(SendMessageRequest instance) =>
    <String, dynamic>{
      'message': instance.message,
      'session_id': instance.sessionId,
    };

SendMessageResponse _$SendMessageResponseFromJson(Map<String, dynamic> json) =>
    SendMessageResponse(
      success: json['success'] as bool,
      response: json['response'] as String,
      files: (json['files'] as List<dynamic>?)
          ?.map((e) => FileInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      sessionId: json['session_id'] as String,
      sessionTitle: json['session_title'] as String,
    );

Map<String, dynamic> _$SendMessageResponseToJson(
        SendMessageResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'response': instance.response,
      'files': instance.files,
      'session_id': instance.sessionId,
      'session_title': instance.sessionTitle,
    };

OdooConfig _$OdooConfigFromJson(Map<String, dynamic> json) => OdooConfig(
      id: (json['id'] as num).toInt(),
      odooUrl: json['odoo_url'] as String,
      odooDb: json['odoo_db'] as String,
      odooUsername: json['odoo_username'] as String,
      isActive: json['is_active'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$OdooConfigToJson(OdooConfig instance) =>
    <String, dynamic>{
      'id': instance.id,
      'odoo_url': instance.odooUrl,
      'odoo_db': instance.odooDb,
      'odoo_username': instance.odooUsername,
      'is_active': instance.isActive,
      'created_at': instance.createdAt.toIso8601String(),
    };

ApiError _$ApiErrorFromJson(Map<String, dynamic> json) => ApiError(
      detail: json['detail'] as String?,
      errors: json['errors'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$ApiErrorToJson(ApiError instance) => <String, dynamic>{
      'detail': instance.detail,
      'errors': instance.errors,
    };
