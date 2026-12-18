import 'package:flutter/material.dart';

import '../api.dart';
import '../dates.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';

class PredictionsScreen extends StatefulWidget {
  const PredictionsScreen({super.key});

  @override
  State<PredictionsScreen> createState() => _PredictionsScreenState();
}

class _PredictionsScreenState extends State<PredictionsScreen> {
  List<Match> _matches = const [];
  bool _loading = true;
  String? _error;

  String _rule = 'ben'; // Ben Rule is the default. Grace has its own button.
  String _status = 'all'; // all | finished
  DateTime _day = today();
  String _search = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await Api.matches();
      if (!mounted) return;
      setState(() {
        _matches = rows;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  List<Match> get _visible {
    final day = isoDay(_day);
    final needle = _search.trim().toLowerCase();
    return _matches.where((match) {
      if (match.day != day) return false;
      if (_status == 'finished' && !match.finished) return false;
      if (needle.isNotEmpty) {
        final haystack =
            '${match.homeTeam} ${match.awayTeam} ${match.league}'.toLowerCase();
        if (!haystack.contains(needle)) return false;
      }
      return true;
    }).toList();
  }

  Future<void> _pickDate() async {
    final chosen = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: today().subtract(const Duration(days: 365)),
      lastDate: today().add(const Duration(days: 2)),
    );
    if (chosen != null) setState(() => _day = chosen);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Football predictions'),
        actions: [
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh, color: Palette.muted),
            tooltip: 'Reload',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
          children: [
            _filters(),
            const SizedBox(height: 12),
            if (_loading)
              const StateNote('Loading predictions…')
            else if (_error != null)
              StateNote(_error!, isError: true, onRetry: _load)
            else if (_visible.isEmpty)
              const StateNote('No published predictions for this day yet.')
            else
              ..._cards(),
          ],
        ),
      ),
    );
  }

  Widget _filters() {
    final days = threeDays();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PillRow(
          children: [
            for (final option in days)
              Pill(
                label: option.title,
                selected: isoDay(_day) == option.iso,
                onTap: () => setState(() => _day = option.date),
              ),
            Pill(
              label: prettyDay(_day),
              selected: !days.any((d) => d.iso == isoDay(_day)),
              onTap: _pickDate,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                onChanged: (value) => setState(() => _search = value),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Search team or league',
                  hintStyle: const TextStyle(fontSize: 13, color: Palette.muted),
                  prefixIcon: const Icon(Icons.search, size: 18, color: Palette.muted),
                  filled: true,
                  fillColor: Palette.card,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Palette.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Palette.border),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        PillRow(
          children: [
            Pill(
              label: 'Ben Rule',
              selected: _rule == 'ben',
              onTap: () => setState(() => _rule = 'ben'),
            ),
            Pill(
              label: 'Grace Rule',
              selected: _rule == 'grace',
              onTap: () => setState(() => _rule = 'grace'),
            ),
            const SizedBox(width: 8),
            Pill(
              label: 'All',
              selected: _status == 'all',
              onTap: () => setState(() => _status = 'all'),
            ),
            Pill(
              label: 'Results',
              selected: _status == 'finished',
              onTap: () => setState(() => _status = 'finished'),
            ),
          ],
        ),
      ],
    );
  }

  List<Widget> _cards() {
    final cards = <Widget>[];
    String? league;
    for (final match in _visible) {
      if (match.league != league) {
        league = match.league;
        cards.add(Padding(
          padding: const EdgeInsets.fromLTRB(2, 14, 2, 8),
          child: Text(
            league,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: Palette.deepGreen,
              letterSpacing: 0.2,
            ),
          ),
        ));
      }
      cards.add(Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: _matchCard(match),
      ));
    }
    return cards;
  }

  Widget _matchCard(Match match) {
    final pick = match.pickFor(_rule);
    final odds = match.oddsFor(_rule);
    final score = match.finished && match.homeScore != null
        ? '${match.homeScore} - ${match.awayScore}'
        : match.time;

    return CardBox(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${match.homeTeam} v ${match.awayTeam}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${match.league} · $score',
                  style: const TextStyle(fontSize: 11.5, color: Palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                pick,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Palette.deepGreen,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                fmtOdds(odds),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Palette.ink,
                ),
              ),
              const SizedBox(height: 6),
              OutcomeBadge(match.finished ? match.outcome : 'Pending'),
            ],
          ),
        ],
      ),
    );
  }
}
