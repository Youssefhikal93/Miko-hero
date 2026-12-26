import 'package:flutter/material.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/models/birthday_book.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/accent_choice_chip.dart';
import 'package:miko_hero/shared/app_icons.dart';

/// Most earlier-book suggestions offered at once.
const int _maximumSuggestions = 12;

/// Highlights this child's own earlier books could offer: the event and the
/// favourite object of each book's memory, and its title.
///
/// Only books of [profileId] are read, never another child's, and only
/// approved ones. Blank and repeated texts are left out and each is cut to the
/// length one highlight may have.
List<String> birthdayHighlightSuggestions(
  Iterable<StoryBook> stories,
  String? profileId,
) {
  if (profileId == null) return const <String>[];
  final seen = <String>{};
  final found = <String>[];
  for (final book in stories) {
    if (book.reviewStatus != StoryReviewStatus.approved) continue;
    final request = book.content.request;
    if (request.profileId != profileId) continue;
    for (final text in <String>[
      request.prompt.memory.event,
      request.prompt.memory.object,
      book.content.title,
    ]) {
      final one = BirthdayBook.cleaned(age: 1, highlights: [text]).highlights;
      if (one.isEmpty || !seen.add(one.first.toLowerCase())) continue;
      found.add(one.first);
      if (found.length >= _maximumSuggestions) return found;
    }
  }
  return found;
}

/// The age a birthday book most likely celebrates: the one [hero] has just
/// turned, or turns within the next two months.
int birthdayAgeFor(ChildProfile hero, DateTime today) =>
    hero.ageOn(DateTime(today.year, today.month, today.day + 60));

/// The lines that say exactly which birthday details go into the request.
///
/// Empty for an ordinary book. The dedication is listed too, marked as staying
/// on this device, so the parent sees everything that was chosen.
List<String> birthdayPreviewLines(AppLocalizations t, BirthdayBook? birthday) {
  if (birthday == null) return const <String>[];
  return <String>[
    t.birthdayPreviewAge(birthday.age),
    for (final highlight in birthday.highlights)
      t.birthdayPreviewHighlight(highlight),
    if (birthday.dedication.isNotEmpty)
      t.birthdayPreviewDedication(birthday.dedication),
  ];
}

/// One clear switch that turns the story into a birthday book, and, while it
/// is on, the age, up to five highlights and an optional dedication.
///
/// Create it with a key that names the child, so choosing another child starts
/// it off. [birthday] is what it starts on (null: off); [defaultAge] is the age
/// offered when the switch is first turned on, and stays editable. It needs no
/// birth date.
class BirthdayBookSection extends StatefulWidget {
  /// Creates the section; [onChanged] gets the choices after every edit, or
  /// null when the switch is off.
  const BirthdayBookSection({
    required this.onChanged,
    required this.defaultAge,
    this.birthday,
    this.suggestions = const <String>[],
    this.enabled = true,
    super.key,
  });

  /// Receives the cleaned choices, or null when the book is ordinary again.
  final ValueChanged<BirthdayBook?> onChanged;

  /// Age to start on when the switch is turned on.
  final int defaultAge;

  /// What the section starts with, so leaving the step and returning keeps it.
  final BirthdayBook? birthday;

  /// Highlights taken from this child's earlier books, tapped to add.
  final List<String> suggestions;

  /// Whether the controls accept input.
  final bool enabled;

  @override
  State<BirthdayBookSection> createState() => _BirthdayBookSectionState();
}

class _BirthdayBookSectionState extends State<BirthdayBookSection> {
  late bool _on = widget.birthday != null;
  late int _age = (widget.birthday?.age ?? widget.defaultAge).clamp(
    BirthdayBook.minimumAge,
    BirthdayBook.maximumAge,
  );
  late final List<TextEditingController> _highlights = <TextEditingController>[
    for (final h in widget.birthday?.highlights ?? const <String>[])
      TextEditingController(text: h),
  ];
  late final _dedication = TextEditingController(
    text: widget.birthday?.dedication ?? '',
  );

  @override
  void dispose() {
    for (final controller in _highlights) {
      controller.dispose();
    }
    _dedication.dispose();
    super.dispose();
  }

  void _emit() {
    widget.onChanged(
      _on
          ? BirthdayBook.cleaned(
              age: _age,
              highlights: _highlights.map((c) => c.text),
              dedication: _dedication.text,
            )
          : null,
    );
  }

  void _addHighlight(String text) {
    if (_highlights.length >= BirthdayBook.maximumHighlights) return;
    setState(() => _highlights.add(TextEditingController(text: text)));
    _emit();
  }

  void _removeHighlight(int index) {
    setState(() => _highlights.removeAt(index).dispose());
    _emit();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: AppTheme.muted);
    final chosen = _highlights.map((c) => c.text.trim().toLowerCase()).toSet();
    final offered = widget.suggestions
        .where((s) => !chosen.contains(s.toLowerCase()))
        .toList(growable: false);
    final full = _highlights.length >= BirthdayBook.maximumHighlights;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SwitchListTile(
          key: const ValueKey<String>('birthday-book-switch'),
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(AppIcons.birthday),
          title: Text(t.birthdayBookTitle, style: theme.textTheme.titleMedium),
          subtitle: Text(t.birthdayBookIntro, style: muted),
          value: _on,
          onChanged: widget.enabled
              ? (value) {
                  setState(() => _on = value);
                  _emit();
                }
              : null,
        ),
        if (_on) ...<Widget>[
          const SizedBox(height: 8),
          Text(t.birthdayAgeLabel, style: theme.textTheme.titleSmall),
          Row(
            children: <Widget>[
              IconButton.filledTonal(
                key: const ValueKey<String>('birthday-age-down'),
                tooltip: t.birthdayYounger,
                icon: const Icon(AppIcons.decrease),
                onPressed: widget.enabled && _age > BirthdayBook.minimumAge
                    ? () {
                        setState(() => _age--);
                        _emit();
                      }
                    : null,
              ),
              Expanded(
                child: Text(
                  t.birthdayAgeYears(_age),
                  key: const ValueKey<String>('birthday-age'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              IconButton.filledTonal(
                key: const ValueKey<String>('birthday-age-up'),
                tooltip: t.birthdayOlder,
                icon: const Icon(AppIcons.increase),
                onPressed: widget.enabled && _age < BirthdayBook.maximumAge
                    ? () {
                        setState(() => _age++);
                        _emit();
                      }
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(t.birthdayHighlightsTitle, style: theme.textTheme.titleSmall),
          for (var i = 0; i < _highlights.length; i++)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      key: ValueKey<String>('birthday-highlight-$i'),
                      controller: _highlights[i],
                      enabled: widget.enabled,
                      maxLength: BirthdayBook.maximumHighlightLength,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (_) => _emit(),
                      decoration: InputDecoration(
                        counterText: '',
                        labelText: t.birthdayHighlightLabel,
                        hintText: t.birthdayHighlightHint,
                      ),
                    ),
                  ),
                  IconButton(
                    key: ValueKey<String>('birthday-highlight-remove-$i'),
                    tooltip: t.birthdayHighlightRemove,
                    icon: const Icon(AppIcons.close),
                    onPressed: widget.enabled
                        ? () => _removeHighlight(i)
                        : null,
                  ),
                ],
              ),
            ),
          if (!full)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const ValueKey<String>('birthday-highlight-add'),
                onPressed: widget.enabled ? () => _addHighlight('') : null,
                icon: const Icon(AppIcons.increase),
                label: Text(t.birthdayHighlightAdd),
              ),
            ),
          if (offered.isNotEmpty && !full) ...<Widget>[
            const SizedBox(height: 4),
            Text(t.birthdayFromBooks, style: muted),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (var i = 0; i < offered.length; i++)
                  AccentChoiceChip(
                    key: ValueKey<String>('birthday-suggestion-$i'),
                    label: Text(offered[i]),
                    selected: false,
                    onSelected: widget.enabled
                        ? () => _addHighlight(offered[i])
                        : null,
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey<String>('birthday-dedication'),
            controller: _dedication,
            enabled: widget.enabled,
            maxLength: BirthdayBook.maximumDedicationLength,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => _emit(),
            decoration: InputDecoration(
              counterText: '',
              labelText: t.birthdayDedicationLabel,
              hintText: t.birthdayDedicationHint,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ],
    );
  }
}
