import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/story_series_index.dart';
import 'package:miko_hero/features/story_creation/story_creation_page.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/parent_gated_action.dart';
import 'package:miko_hero/shared/story_card.dart';

/// The approved books of [story]'s series on the same child's shelf, in volume
/// order, [story] included.
List<StoryBook> approvedSeriesBooks(StorySeriesIndex index, StoryBook story) {
  final profileId = story.content.request.profileId;
  return <StoryBook>[
    for (final book in index.membersOf(story))
      if (book.reviewStatus == StoryReviewStatus.approved &&
          book.content.request.profileId == profileId)
        book,
  ];
}

/// Opens the story form for the next volume of [story], behind the parent gate.
Future<void> continueStoryWithParentGate(
  BuildContext context,
  WidgetRef ref,
  StoryBook story,
) {
  return runParentGatedAction<bool, void>(
    context,
    ref,
    confirm: (context) async => true,
    run: (context, _) async => context.go(
      Uri(
        path: '/create',
        queryParameters: <String, String>{
          continueStoryQueryParameter: story.id,
        },
      ).toString(),
    ),
    report: (text, _) => null,
  );
}

/// Lists every book of [story]'s series so the whole story can be found
/// together; tapping one opens it.
Future<void> showStorySeriesSheet(
  BuildContext context,
  List<StoryBook> books,
  StoryBook current,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: (sheet) {
      final text = AppLocalizations.of(sheet);
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                text.moreOfThisStoryTitle(books.length),
                style: Theme.of(sheet).textTheme.titleLarge,
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: <Widget>[
                  for (final book in books)
                    ListTile(
                      key: ValueKey<String>('series-book-${book.id}'),
                      minVerticalPadding: 12,
                      selected: book.id == current.id,
                      leading: SeriesVolumeLabel(
                        volume: StorySeriesIndex.volumeOf(book),
                      ),
                      title: Text(book.content.title),
                      onTap: () {
                        Navigator.of(sheet).pop();
                        context.go('/story/${book.id}');
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}
