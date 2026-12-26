import 'package:miko_hero/core/generation/cloud_book_draft.dart';
import 'package:miko_hero/core/models/story_models.dart';

/// Durable lifecycle states for one local story-generation request.
enum GenerationJobStatus {
  /// Saved request waiting for the parent to start or retry generation.
  queued,

  /// Request currently being processed by the configured generator.
  running,

  /// Last generation attempt failed and can be retried safely.
  failed,
}

/// One persisted generation request retained until a draft is stored.
class GenerationJob {
  /// Creates a durable job from a validated request and lifecycle state.
  const GenerationJob({
    required this.id,
    required this.createdAt,
    required this.request,
    required this.status,
    this.draft,
  });

  /// Stable identity used to make completed story persistence idempotent.
  final String id;

  /// UTC time used to order pending requests oldest first.
  final DateTime createdAt;

  /// Complete profile, prompt, language, length, and style request snapshot.
  final StoryRequest request;

  /// Current persisted generation lifecycle state.
  final GenerationJobStatus status;

  /// Written half of a cloud book that stopped before every picture was
  /// drawn, or null when no story text exists yet.
  final CloudBookDraft? draft;

  /// Converts one pending request into local JSON.
  Map<String, Object> toJson() {
    return <String, Object>{
      'id': id,
      'createdAt': createdAt.toIso8601String(),
      'request': request.toJson(),
      'status': status.name,
      if (draft != null) 'draft': draft!.toJson(),
    };
  }

  /// Validates and restores one current-schema generation job.
  factory GenerationJob.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final createdAt = json['createdAt'];
    final request = json['request'];
    final status = json['status'];
    final draft = json['draft'];
    if (id is! String ||
        id.trim().isEmpty ||
        createdAt is! String ||
        request is! Map<String, Object?> ||
        status is! String ||
        (draft != null && draft is! Map<String, Object?>)) {
      throw const FormatException('Malformed generation job.');
    }
    try {
      return GenerationJob(
        id: id,
        createdAt: DateTime.parse(createdAt).toUtc(),
        request: StoryRequest.fromJson(request),
        status: GenerationJobStatus.values.byName(status),
        draft: _readDraft(draft),
      );
    } on ArgumentError {
      throw const FormatException('Unsupported generation job status.');
    }
  }

  /// Returns the same durable request with a new lifecycle state.
  GenerationJob withStatus(GenerationJobStatus savedStatus) {
    return GenerationJob(
      id: id,
      createdAt: createdAt,
      request: request,
      status: savedStatus,
      draft: draft,
    );
  }

  /// Returns the same request carrying the written story saved so far.
  GenerationJob withDraft(CloudBookDraft savedDraft) {
    return GenerationJob(
      id: id,
      createdAt: createdAt,
      request: request,
      status: status,
      draft: savedDraft,
    );
  }
}

/// Restores a saved draft, or null when it is unreadable.
///
/// A damaged draft must not make the whole queue unreadable: the request
/// itself is still good, and the book is simply written again.
CloudBookDraft? _readDraft(Object? json) {
  if (json is! Map<String, Object?>) return null;
  try {
    return CloudBookDraft.fromJson(json);
  } on FormatException {
    return null;
  }
}
