import 'package:flutter/material.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/models/story_series.dart';
import 'package:miko_hero/l10n/app_localizations.dart';

/// The preview a parent sees before a sequel is written: what the earlier book
/// lends to the new one, each part switched on by default.
///
/// Nothing is sent until the parent writes the story; any person, place or
/// event can be switched off, and events can be reworded. Create it with a key
/// that names the book it continues, so another book starts from its own
/// recap.
class SeriesContinuitySection extends StatefulWidget {
  /// Creates the preview of [recap] for volume [volume]; [onChanged] gets the
  /// recap the parent settled on after each edit.
  const SeriesContinuitySection({
    required this.volume,
    required this.recap,
    required this.onChanged,
    this.enabled = true,
    super.key,
  });

  /// Volume number the new book will have.
  final int volume;

  /// What the earlier book offers.
  final StorySeriesRecap recap;

  /// Receives the recap with only the chosen parts, after each edit.
  final ValueChanged<StorySeriesRecap> onChanged;

  /// Whether the switches and fields accept input.
  final bool enabled;

  @override
  State<SeriesContinuitySection> createState() =>
      _SeriesContinuitySectionState();
}

class _SeriesContinuitySectionState extends State<SeriesContinuitySection> {
  // What the earlier book offered; the parent's choices are applied to this,
  // never to the recap the form currently holds, so a part switched off can be
  // switched on again.
  late final StorySeriesRecap _offered = widget.recap;
  late final List<bool> _people = _on(_offered.people);
  late final List<bool> _places = _on(_offered.places);
  late final List<bool> _eventOn = _on(_offered.events);
  late final List<TextEditingController> _events = <TextEditingController>[
    for (final event in _offered.events) TextEditingController(text: event),
  ];

  static List<bool> _on(List<String> items) =>
      List<bool>.filled(items.length, true);

  @override
  void dispose() {
    for (final controller in _events) {
      controller.dispose();
    }
    super.dispose();
  }

  List<String> _kept(List<String> items, List<bool> on) => <String>[
    for (var i = 0; i < items.length; i++)
      if (on[i]) items[i],
  ];

  void _changed() {
    setState(() {});
    widget.onChanged(
      _offered.copyWith(
        people: _kept(_offered.people, _people),
        places: _kept(_offered.places, _places),
        events: <String>[
          for (var i = 0; i < _events.length; i++)
            if (_eventOn[i]) _events[i].text,
        ],
      ),
    );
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
    final recap = _offered;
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
              _switches('person', recap.people, _people),
            ],
            if (recap.places.isNotEmpty) ...<Widget>[
              _heading(theme, t.seriesPlacesHeading),
              _switches('place', recap.places, _places),
            ],
            if (recap.events.isNotEmpty) ...<Widget>[
              _heading(theme, t.seriesEventsHeading),
              for (var i = 0; i < _events.length; i++)
                Row(
                  children: <Widget>[
                    Checkbox(
                      key: ValueKey<String>('series-event-on-$i'),
                      value: _eventOn[i],
                      onChanged: widget.enabled
                          ? (value) {
                              _eventOn[i] = value ?? false;
                              _changed();
                            }
                          : null,
                    ),
                    Expanded(
                      child: TextField(
                        key: ValueKey<String>('series-event-$i'),
                        controller: _events[i],
                        enabled: widget.enabled && _eventOn[i],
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
