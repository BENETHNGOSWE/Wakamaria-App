import 'package:flutter/material.dart';

import '../api.dart';
import '../dates.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';

const _targets = [1.5, 2.0, 3.0, 4.0];
const _letters = 'ABCDEFGH';

class SlipsScreen extends StatefulWidget {
  const SlipsScreen({super.key});

  @override
  State<SlipsScreen> createState() => _SlipsScreenState();
}

class _SlipsScreenState extends State<SlipsScreen> {
  final Map<String, SlipDay?> _cache = {};
  final Set<String> _loadingDays = {};

  String? _openDate; // which day's slips are showing
  Object? _target = 1.5; // a double from _targets, or the string 'risk'
  String? _error;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final day = threeDays()[1]; // today
    _openDate = day.iso;
    _load(day.iso);
  }

  Future<void> _load(String day) async {
    if (_cache.containsKey(day) || _loadingDays.contains(day)) return;
    _loadingDays.add(day);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await Api.slips(day);
      if (!mounted) return;
      setState(() {
        _cache[day] = data;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    } finally {
      _loadingDays.remove(day);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Football slip'),
        actions: [
          IconButton(
            onPressed: () {
              _cache.clear();
              final day = _openDate ?? threeDays()[1].iso;
              _load(day);
              setState(() {});
            },
            icon: const Icon(Icons.refresh, color: Palette.muted),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
        children: [
          const Text(
            'Built from our own published picks. 1.5 to 4 odds come from the '
            'Grace Rule; the high-risk block is two or three matches on longer '
            'prices.',
            style: TextStyle(fontSize: 12.5, color: Palette.muted, height: 1.5),
          ),
          const SizedBox(height: 12),
          _daySection(),
        ],
      ),
    );
  }

  Widget _daySection() {
    final days = threeDays();
    final active = threeDays()
        .firstWhere((d) => d.iso == _openDate, orElse: () => days[1]);
    final data = _cache[active.iso];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PillRow(
          children: [
            for (final option in days)
              Pill(
                label: option.title,
                selected: option.iso == active.iso,
                onTap: () {
                  setState(() {
                    _openDate = option.iso;
                    _target = 1.5;
                  });
                  _load(option.iso);
                },
              ),
          ],
        ),
        const SizedBox(height: 10),
        PillRow(
          children: [
            for (final target in _targets)
              Pill(
                label: '${target == 1.5 ? '1.5' : target.toInt()} odds',
                selected: _target == target,
                onTap: () => setState(() => _target = target),
                disabled: data != null && data.groupFor(target) == null,
              ),
            Pill(
              label: 'High risk 5+',
              tone: Palette.risk,
              selected: _target == 'risk',
              onTap: () => setState(() => _target = 'risk'),
              disabled: data != null && data.risky.isEmpty,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _body(data),
      ],
    );
  }

  Widget _body(SlipDay? data) {
    if (_loading && data == null) return const StateNote('Loading slips…');
    if (_error != null) {
      return StateNote(
        _error!,
        isError: true,
        onRetry: () {
          _cache.remove(_openDate);
          _load(_openDate ?? threeDays()[1].iso);
        },
      );
    }
    if (data == null) return const StateNote('Loading slips…');
    if (data.matches == 0) {
      return const StateNote('No published predictions for this day yet.');
    }

    if (_target == 'risk') {
      if (data.risky.isEmpty) {
        return const StateNote('No high-risk slip this day.');
      }
      return Column(
        children: [
          for (var i = 0; i < data.risky.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _slipCard(data.risky[i], i, data.risky.length, isRisk: true),
            ),
        ],
      );
    }

    final group = data.groupFor(_target as double);
    if (group == null) {
      return const StateNote('No slip at these odds for this day.');
    }
    return Column(
      children: [
        for (var i = 0; i < group.slips.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _slipCard(group.slips[i], i, group.slips.length),
          ),
      ],
    );
  }

  Widget _slipCard(Slip slip, int index, int total, {bool isRisk = false}) {
    final name = isRisk
        ? (total > 1 ? 'High risk ${_letters[index]}' : 'High risk')
        : (total > 1 ? 'Slip ${_letters[index]}' : 'Slip');
    final outcome = slip.won == null
        ? 'Pending'
        : (slip.won == true ? 'Win' : 'Lose');

    return CardBox(
      padding: EdgeInsets.zero,
      background: isRisk ? Palette.riskSoft : Palette.card,
      borderColor: isRisk ? const Color(0xFFF0DCC4) : Palette.border,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            decoration: BoxDecoration(
              color: isRisk ? Palette.riskSoft : Palette.soft,
              border: const Border(bottom: BorderSide(color: Palette.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: isRisk ? Palette.risk : Palette.deepGreen,
                    ),
                  ),
                ),
                Text(
                  '${slip.legs.length} ${slip.legs.length == 1 ? 'match' : 'matches'}',
                  style: const TextStyle(fontSize: 11.5, color: Palette.muted),
                ),
              ],
            ),
          ),
          for (final leg in slip.legs) _legRow(leg),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Palette.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: 'Total odds ',
                      style: const TextStyle(fontSize: 12.5, color: Palette.muted),
                      children: [
                        TextSpan(
                          text: fmtOdds(slip.odds),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Palette.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                OutcomeBadge(outcome),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _legRow(SlipLeg leg) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF3F6F3))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${leg.homeTeam} v ${leg.awayTeam}',
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(
                  '${leg.league} · ${leg.time}',
                  style: const TextStyle(fontSize: 11, color: Palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            leg.prediction,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: Palette.deepGreen,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            fmtOdds(leg.odds),
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
