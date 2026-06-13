/// Session data model — records each recitation session
class Session {
  const Session({
    required this.id,
    required this.mantraId,
    required this.mantraName,
    required this.startedAt,
    this.endedAt,
    required this.targetCount,
    required this.achievedCount,
    required this.isCompleted,
    required this.durationSeconds,
    this.notes,
  });

  final String id;
  final String mantraId;
  final String mantraName; // Denormalized for history display
  final DateTime startedAt;
  final DateTime? endedAt;
  final int targetCount;
  final int achievedCount;
  final bool isCompleted;
  final int durationSeconds;
  final String? notes;

  String get formattedDuration {
    final minutes = durationSeconds ~/ 60;
    final seconds = durationSeconds % 60;
    if (minutes == 0) return '${seconds}s';
    if (seconds == 0) return '${minutes}m';
    return '${minutes}m ${seconds}s';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mantra_id': mantraId,
      'started_at': startedAt.toIso8601String(),
      'ended_at': endedAt?.toIso8601String(),
      'target_count': targetCount,
      'achieved_count': achievedCount,
      'is_completed': isCompleted ? 1 : 0,
      'duration_seconds': durationSeconds,
      'notes': notes,
    };
  }

  factory Session.fromMap(Map<String, dynamic> map) {
    return Session(
      id: map['id'] as String,
      mantraId: map['mantra_id'] as String,
      mantraName: map['mantra_name'] as String? ?? '',
      startedAt: DateTime.parse(map['started_at'] as String),
      endedAt:
          map['ended_at'] != null ? DateTime.parse(map['ended_at'] as String) : null,
      targetCount: map['target_count'] as int,
      achievedCount: map['achieved_count'] as int,
      isCompleted: (map['is_completed'] as int) == 1,
      durationSeconds: map['duration_seconds'] as int,
      notes: map['notes'] as String?,
    );
  }
}

/// Runtime active session state (not persisted directly)
class ActiveSession {
  const ActiveSession({
    required this.sessionId,
    required this.mantra,
    required this.targetCount,
    required this.achievedCount,
    required this.status,
    required this.startedAt,
    this.pausedAt,
    required this.elapsedSeconds,
  });

  final String sessionId;
  final dynamic mantra; // Mantra model
  final int targetCount;
  final int achievedCount;
  final SessionStatus status;
  final DateTime startedAt;
  final DateTime? pausedAt;
  final int elapsedSeconds;

  double get progress =>
      targetCount > 0 ? (achievedCount / targetCount).clamp(0.0, 1.0) : 0.0;
  int get remaining => (targetCount - achievedCount).clamp(0, targetCount);

  ActiveSession copyWith({
    int? achievedCount,
    SessionStatus? status,
    DateTime? pausedAt,
    int? elapsedSeconds,
  }) {
    return ActiveSession(
      sessionId: sessionId,
      mantra: mantra,
      targetCount: targetCount,
      achievedCount: achievedCount ?? this.achievedCount,
      status: status ?? this.status,
      startedAt: startedAt,
      pausedAt: pausedAt ?? this.pausedAt,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
    );
  }
}

enum SessionStatus { active, paused }
