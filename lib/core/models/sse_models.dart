import 'package:equatable/equatable.dart';
import 'models.dart';

/// SSE Event wrapper
class SSEEvent extends Equatable {
  final String type;
  final Map<String, dynamic> data;

  const SSEEvent({
    required this.type,
    required this.data,
  });

  /// Check if this is a step_started event
  bool get isStepStarted => type == 'step_started';

  /// Check if this is a step_completed event
  bool get isStepCompleted => type == 'step_completed';

  /// Check if this is a complete event
  bool get isComplete => type == 'complete';

  /// Check if this is an error event
  bool get isError => type == 'error';

  /// Parse as step data (for step_started and step_completed)
  SSEStepData? get stepData {
    if (isStepStarted || isStepCompleted) {
      return SSEStepData.fromJson(data);
    }
    return null;
  }

  /// Parse as complete data
  SSECompleteData? get completeData {
    if (isComplete) {
      return SSECompleteData.fromJson(data);
    }
    return null;
  }

  /// Parse as error data
  SSEErrorData? get errorData {
    if (isError) {
      return SSEErrorData.fromJson(data);
    }
    return null;
  }

  @override
  List<Object?> get props => [type, data];
}

/// Step data for step_started and step_completed events
class SSEStepData extends Equatable {
  final String step;
  final String message;

  const SSEStepData({
    required this.step,
    required this.message,
  });

  factory SSEStepData.fromJson(Map<String, dynamic> json) {
    return SSEStepData(
      step: json['step'] as String? ?? '',
      message: json['message'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [step, message];
}

/// Complete data for the complete event
class SSECompleteData extends Equatable {
  final String response;
  final List<FileInfo> files;
  final String sessionId;
  final String sessionTitle;

  const SSECompleteData({
    required this.response,
    required this.files,
    required this.sessionId,
    required this.sessionTitle,
  });

  factory SSECompleteData.fromJson(Map<String, dynamic> json) {
    final filesList = json['files'] as List<dynamic>? ?? [];
    return SSECompleteData(
      response: json['response'] as String? ?? '',
      files: filesList
          .map((f) => FileInfo.fromJson(f as Map<String, dynamic>))
          .toList(),
      sessionId: json['session_id'] as String? ?? '',
      sessionTitle: json['session_title'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [response, files, sessionId, sessionTitle];
}

/// Error data for the error event
class SSEErrorData extends Equatable {
  final String step;
  final String message;

  const SSEErrorData({
    required this.step,
    required this.message,
  });

  factory SSEErrorData.fromJson(Map<String, dynamic> json) {
    return SSEErrorData(
      step: json['step'] as String? ?? 'error',
      message: json['message'] as String? ?? 'Unknown error occurred',
    );
  }

  @override
  List<Object?> get props => [step, message];
}

/// Enum for processing steps
enum ProcessingStep {
  supervisor('supervisor', 'Analyzing'),
  worker('worker', 'Processing'),
  formatting('formatting', 'Formatting');

  final String value;
  final String displayName;

  const ProcessingStep(this.value, this.displayName);

  static ProcessingStep? fromString(String value) {
    for (final step in ProcessingStep.values) {
      if (step.value == value) {
        return step;
      }
    }
    return null;
  }
}
