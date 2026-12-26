import 'package:flutter/material.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/models/story_series.dart';
import 'package:miko_hero/l10n/app_localizations.dart';

/// What the parent keeps of an earlier book's recap.
///
/// Held by the form rather than the section, so a part switched off can be
/// switched on again after leaving the step and coming back.
class SeriesRecapChoices {
  /// Starts with every part of [offered] switched on.
  SeriesRecapChoices(this.offered)
    : people = _on(offered.people),
      places = _on(offered.places),
      eventOn = _on(offered.events),
      events = List<String>.of(offered.events);

  /// What the earlier book offered; it never changes.
  final StorySeriesRecap offered;

  /// Which people, places and events are switched on.
  final List<bool> people, places, eventOn;

  /// The events as the parent worded them.
  final List<String> events;

  static List<bool> _on(List<String> items) =>
      List<bool>.filled(items.length, true);

  static List<String> _kept(List<String> items, List<bool> on) => <String>[
    for (var i = 0; i < items.length; i++)
      if (on[i]) items[i],
  ];

  /// The recap with only the chosen parts.
  StorySeriesRecap get recap => offered.copyWith(
    people: _kept(offered.people, people),
    places: _kept(offered.places, places),
    events: _kept(events, eventOn),
  );
}

/// The preview a parent sees before a sequel is written: what the earlier book
/// lends to the new one, each part switched on by default.
///
/// Nothing is sent until the parent writes the story; any person, place or
/// event can be switched off, and events can be reworded. Create it with a key
/// that names the book it continues, so another book starts from its own
/// recap.
class SeriesContinuitySection extends StatefulWidget {
  /// Creates the preview of [choices] for volume [volume]; [onChanged] gets the
  /// recap the parent settled on after each edit.
  const SeriesContinuitySection({
    required this.volume,
    required this.choices,
    required this.onChanged,
    this.enabled = true,
    super.key,
  });

  /// Volume number the new book will have.
  final int volume;

  /// What the earlier book offers and what is kept of it.
  final SeriesRecapChoices choices;

  /// Receives the recap with only the chosen parts, after each edit.
  final ValueChanged<StorySeriesRecap> onChanged;

  /// Whether the switches and fields accept input.
  final bool enabled;

  @override
  State<SeriesContinuitySection> createState() =>
      _SeriesContinuitySectionState();
}

class _SeriesContinuitySectionState extends State<SeriesContinuitySection> {
  late final SeriesRecapChoices _choices = widget.choices;
  late final List<TextEditingController> _events = <TextEditingController>[
    for (final event in _choices.events) TextEditingController(text: event),
  ];

  @override
  void dispose() {
    for (final controller in _events) {
      controller.dispose();
    }
    super.dispose();
  }

  void _changed() {
    setState(() {
      for (var i = 0; i < _events.length; i++) {
        _choices.events[i] = _events[i].text;
      }
    });
    widget.onChanged(_choices.recap);
  }

  Widget _heading(ThemeData theme, String label) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 4),
    child: Text(label, style: theme.textTheme.titleMedium),
  );

  Widget _switches(String group, List<String> items, List<bool> on) {
    return Column(
      children: <Widget>[
        for (var i = 0; i < items.length; i++)
          CheckboxListTile(
            key: ValueKey<String>('series-$group-$i'),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: on[i],
            title: Text(items[i]),
            onChanged: widget.enabled
                ? (value) {
                    on[i] = value ?? false;
                    _changed();
                  }
                : null,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final recap = _choices.offered;
    return Material(
      key: const ValueKey<String>('series-continuity'),
      color: AppSurfaces.of(context).tile,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              t.seriesContinuityTitle(widget.volume, recap.previousTitle),
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              t.seriesContinuityIntro,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.muted,
              ),
            ),
            if (recap.people.isNotEmpty) ...<Widget>[
              _heading(theme, t.seriesPeopleHeading),
              _switches('person', recap.people, _choices.people),
            ],
            if (recap.places.isNotEmpty) ...<Widget>[
              _heading(theme, t.seriesPlacesHeading),
              _switches('place', recap.places, _choices.places),
            ],
            if (recap.events.isNotEmpty) ...<Widget>[
              _heading(theme, t.seriesEventsHeading),
              for (var i = 0; i < _events.length; i++)
                Row(
                  children: <Widget>[
                    Checkbox(
                      key: ValueKey<String>('series-event-on-$i'),
                      value: _choices.eventOn[i],
                      onChanged: widget.enabled
                          ? (value) {
                              _choices.eventOn[i] = value ?? false;
                              _changed();
                            }
                          : null,
                    ),
                    Expanded(
                      child: TextField(
                        key: ValueKey<String>('series-event-$i'),
                        controller: _events[i],
                        enabled: widget.enabled && _choices.eventOn[i],
                        maxLength: StorySeriesRecap.maximumEventLength,
                        minLines: 1,
                        maxLines: 3,
                        onChanged: (_) => _changed(),
                        decoration: InputDecoration(
                          counterText: '',
                          labelText: t.seriesEventField,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }
}
