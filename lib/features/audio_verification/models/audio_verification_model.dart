
class AudioVerificationSurvey {
  const AudioVerificationSurvey({
    required this.surveyId,
    required this.surveyTitle,
    required this.surveyCode,
    required this.pendingResponses,
    required this.totalResponses,
    required this.audioFields,
  });

  final String surveyId;
  final String surveyTitle;
  final String surveyCode;
  final int pendingResponses;
  final int totalResponses;
  final List<AudioField> audioFields;

  factory AudioVerificationSurvey.fromJson(Map<String, dynamic> j) {
    return AudioVerificationSurvey(
      surveyId: '${j['survey_id'] ?? ''}',
      surveyTitle: '${j['survey_title'] ?? ''}',
      surveyCode: '${j['survey_code'] ?? ''}',
      pendingResponses: _int(j['pending_responses']),
      totalResponses: _int(j['total_responses']),
      audioFields: (j['audio_fields'] as List? ?? [])
          .whereType<Map>()
          .map(
            (e) => AudioField.fromJson(
          Map<String, dynamic>.from(e),
        ),
      )
          .toList(),
    );
  }
}

class AudioField {
  const AudioField({
    required this.fieldName,
    required this.fieldLabel,
    required this.sortOrder,
  });

  final String fieldName;
  final String fieldLabel;
  final int sortOrder;

  factory AudioField.fromJson(Map<String, dynamic> j) {
    return AudioField(
      fieldName: '${j['field_name'] ?? ''}',
      fieldLabel: '${j['field_label'] ?? j['field_name'] ?? 'Audio'}',
      sortOrder: _int(j['sort_order']),
    );
  }
}

// --------------------------------------------------
// AUDIO VERIFICATION FILTER FIELD
// --------------------------------------------------

class AudioVerificationFilterField {
  const AudioVerificationFilterField({
    required this.fieldName,
    required this.label,
    required this.fieldType,
    required this.values,
  });

  final String fieldName;
  final String label;
  final String fieldType;

  // Available values for the selected question dropdown.
  final List<String> values;

  factory AudioVerificationFilterField.fromJson(
      Map<String, dynamic> j,
      ) {
    return AudioVerificationFilterField(
      fieldName: _string(j['field_name']),
      label: _string(
        j['label'],
        fallback: _string(j['field_name'], fallback: 'Question'),
      ),
      fieldType: _string(j['field_type']),
      values: (j['values'] as List? ?? [])
          .where((value) => value != null)
          .map((value) => value.toString())
          .toList(),
    );
  }
}

// --------------------------------------------------
// AUDIO VERIFICATION RESPONSE
// --------------------------------------------------

class AudioVerificationResponse {
  const AudioVerificationResponse({
    required this.responseId,
    required this.phone,
    required this.audioFiles,
    this.submittedAt,
    this.isVerifiedByCaller = false,
    this.verificationStatus = 'Pending',
    this.questionsAndAnswers = const [],
  });

  final int responseId;
  final String phone;
  final List<AudioVerificationFile> audioFiles;

  final String? submittedAt;
  final bool isVerifiedByCaller;
  final String verificationStatus;

  final List<AudioQuestionAnswer> questionsAndAnswers;

  factory AudioVerificationResponse.fromJson(
      Map<String, dynamic> j,
      ) {
    return AudioVerificationResponse(
      responseId: _int(j['response_id']),
      phone: _string(j['phone']),
      submittedAt: j['submitted_at']?.toString(),
      isVerifiedByCaller: _bool(j['is_verified_by_caller']),
      verificationStatus:
      _string(j['verification_status'], fallback: 'Pending'),
      audioFiles: (j['audio_files'] as List? ?? [])
          .whereType<Map>()
          .map(
            (e) => AudioVerificationFile.fromJson(
          Map<String, dynamic>.from(e),
        ),
      )
          .toList(),
      questionsAndAnswers:
      (j['questions_and_answers'] as List? ?? [])
          .whereType<Map>()
          .map(
            (e) => AudioQuestionAnswer.fromJson(
          Map<String, dynamic>.from(e),
        ),
      )
          .toList(),
    );
  }
}

// --------------------------------------------------
// QUESTIONS AND ANSWERS
// --------------------------------------------------

class AudioQuestionAnswer {
  const AudioQuestionAnswer({
    required this.fieldName,
    required this.label,
    required this.fieldType,
    required this.answer,
  });

  final String fieldName;
  final String label;
  final String fieldType;

  // Dynamic because API can return:
  // String, int, double, List, Map or null.
  final dynamic answer;

  factory AudioQuestionAnswer.fromJson(
      Map<String, dynamic> j,
      ) {
    return AudioQuestionAnswer(
      fieldName: _string(j['field_name']),
      label: _string(
        j['label'],
        fallback: _string(j['field_name'], fallback: 'Question'),
      ),
      fieldType: _string(j['field_type']),
      answer: j['answer'],
    );
  }

  // Converts different answer types into readable text.
  String get formattedAnswer {
    return formatAudioAnswer(answer);
  }
}

// --------------------------------------------------
// AUDIO FILE
// --------------------------------------------------

class AudioVerificationFile {
  const AudioVerificationFile({
    required this.url,
    required this.fieldName,
  });

  final String url;
  final String fieldName;

  factory AudioVerificationFile.fromJson(
      Map<String, dynamic> j,
      ) {
    return AudioVerificationFile(
      url: _string(j['url']),
      fieldName: _string(j['field_name']),
    );
  }
}

// --------------------------------------------------
// AUDIO VERIFICATION DASHBOARD
// --------------------------------------------------

class AudioVerificationDashboard {
  const AudioVerificationDashboard({
    required this.totalAssigned,
    required this.totalCompleted,
    required this.totalPending,
    required this.totalAudioSeconds,
    required this.totalListenedSeconds,
    required this.overallPercentage,
  });

  final int totalAssigned;
  final int totalCompleted;
  final int totalPending;
  final int totalAudioSeconds;
  final int totalListenedSeconds;
  final double overallPercentage;

  factory AudioVerificationDashboard.fromJson(
      Map<String, dynamic> j,
      ) {
    return AudioVerificationDashboard(
      totalAssigned: _int(j['total_assigned']),
      totalCompleted: _int(j['total_completed']),
      totalPending: _int(j['total_pending']),
      totalAudioSeconds: _int(j['total_audio_seconds']),
      totalListenedSeconds: _int(j['total_listened_seconds']),
      overallPercentage: _double(j['overall_percentage']),
    );
  }
}

// --------------------------------------------------
// AUDIO PLAYBACK EVENT
// --------------------------------------------------

class AudioPlaybackEvent {
  const AudioPlaybackEvent({
    required this.responseId,
    required this.audioFileUrl,
    required this.eventType,
    required this.positionSeconds,
    required this.eventAt,
  });

  final int responseId;
  final String audioFileUrl;
  final String eventType;
  final String eventAt;
  final double positionSeconds;

  Map<String, dynamic> toJson() {
    return {
      'response_id': responseId,
      'audio_file_url': audioFileUrl,
      'event_type': eventType,
      'position_seconds': positionSeconds,
      'event_at': eventAt,
    };
  }
}

// --------------------------------------------------
// HELPER FUNCTIONS
// --------------------------------------------------

int _int(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse('$value') ?? 0;
}

double _double(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse('$value') ?? 0.0;
}

bool _bool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;

  if (value is String) {
    return value.toLowerCase() == 'true' || value == '1';
  }

  return false;
}

String _string(
    dynamic value, {
      String fallback = '',
    }) {
  if (value == null) return fallback;
  return value.toString();
}

// Safely formats text, number, list, map and null answers.
String formatAudioAnswer(dynamic value) {
  if (value == null) return '—';

  if (value is String) {
    return value.trim().isEmpty ? '—' : value;
  }

  if (value is num || value is bool) {
    return value.toString();
  }

  if (value is List) {
    if (value.isEmpty) return '—';

    return value
        .map((item) => formatAudioAnswer(item))
        .where((item) => item != '—')
        .join(', ');
  }

  if (value is Map) {
    if (value.isEmpty) return '—';

    return value.entries.map((entry) {
      return '${entry.key}: ${formatAudioAnswer(entry.value)}';
    }).join('\n');
  }

  return value.toString();
}
