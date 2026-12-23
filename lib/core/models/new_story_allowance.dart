import 'package:miko_hero/core/models/app_state.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/story_models.dart';

/// Unread books a child may have waiting before a new story pauses.
const defaultUnreadStoryLimit = 3;

/// Value of the unread-books setting that switches the limit off.
const unreadStoryLimitOff = 0;

/// The limits a parent can pick, [unreadStoryLimitOff] first.
const unreadStoryLimitChoices = <int>[unreadStoryLimitOff, 1, 2, 3, 5, 10];

/// Reads a stored limit, falling back to the default for anything unknown.
///
/// Older saves have no limit at all, and a damaged value must never switch the
/// guard off by accident, so only the listed choices are believed.
int readUnreadStoryLimit(Object? stored) {
  return stored is int && unreadStoryLimitChoices.contains(stored)
      ? stored
      : defaultUnreadStoryLimit;
}

/// What a child may do about a new story right now.
enum NewStoryVerdict {
  /// A new story may be started.
  allowed,

  /// Too many books wait to be read; [NewStoryAllowance.suggestion] is one.
  readFirst,

  /// Only stories waiting for a parent are left, so a parent has to look.
  parentToCheck,
}

/// The answer to "may this child start a new story?", with where to go next.
class NewStoryAllowance {
  const NewStoryAllowance._(this.verdict, this.unreadCount, this.suggestion);

  /// Whether a story may be started, and if not, why.
  final NewStoryVerdict verdict;

  /// Approved books not finished plus drafts waiting, for this child.
  final int unreadCount;

  /// The book to open instead, set only for [NewStoryVerdict.readFirst].
  final StoryBook? suggestion;

  /// Whether a new story may be started.
  bool get isAllowed => verdict == NewStoryVerdict.allowed;

  /// The route a "new story" action leads to for this answer.
  String get route {
    return switch (verdict) {
      NewStoryVerdict.allowed => '/create',
      NewStoryVerdict.readFirst => '/story/${suggestion!.id}',
      NewStoryVerdict.parentToCheck => '/review',
    };
  }
}

/// Decides whether [profileId] may start a new story, from stored state alone.
///
/// The single rule every way into a new story asks: Home, the library, the
/// create page and the controller that starts the writing. Unread means an
/// approved book of that child not in their finished list, plus that child's
/// drafts waiting for a parent. A null or unknown child, or a limit of
/// [unreadStoryLimitOff], is always allowed. Resuming a book and importing a
/// story file never ask.
NewStoryAllowance newStoryAllowance(AppState state, String? profileId) {
  final profile = profileId == null ? null : state.profileById(profileId);
  final limit = state.unreadStoryLimit;
  if (profile == null || limit == unreadStoryLimitOff) {
    return const NewStoryAllowance._(NewStoryVerdict.allowed, 0, null);
  }
  final shelf = state.storiesForProfile(profile.id);
  final unreadBooks = shelf
      .where((story) => !profile.finishedStoryIds.contains(story.id))
      .length;
  final drafts = state.draftStories
      .where((story) => story.content.request.profileId == profile.id)
      .length;
  final unread = unreadBooks + drafts;
  if (unread < limit) {
    return NewStoryAllowance._(NewStoryVerdict.allowed, unread, null);
  }
  final book = nextBookToRead(shelf, profile);
  return book == null
      ? NewStoryAllowance._(NewStoryVerdict.parentToCheck, unread, null)
      : NewStoryAllowance._(NewStoryVerdict.readFirst, unread, book);
}

/// The last paused book of [profile], else the newest one not yet finished.
///
/// [shelf] is the child's approved books, newest first.
StoryBook? nextBookToRead(List<StoryBook> shelf, ChildProfile? profile) {
  if (profile == null) return null;
  final byId = {for (final story in shelf) story.id: story};
  for (final id in profile.bookmarks.keys.toList().reversed) {
    final story = byId[id];
    if (story != null &&
        profile.resumeIndex(id, story.content.pages.length) > 0) {
      return story;
    }
  }
  for (final story in shelf) {
    if (!profile.finishedStoryIds.contains(story.id)) return story;
  }
  return null;
}

/// Raised when a story is started for a child who is at the reading limit.
class NewStoryLimitException implements Exception {
  /// Creates the refusal carrying the allowance that caused it.
  const NewStoryLimitException(this.allowance);

  /// Why the story was refused.
  final NewStoryAllowance allowance;

  @override
  String toString() => 'New story refused: reading limit reached.';
}
