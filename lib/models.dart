/// Plain data classes. No code generation, no build_runner — that is what keeps
/// the build fast and the APK small.

class Match {
  final String name;
  final String league;
  final String homeTeam;
  final String awayTeam;
  final String kickoff; // "2026-12-02 15:00:00"
  final String prediction;
  final double odds;
  final double confidence;
  final bool confirmed;
  final int? homeScore;
  final int? awayScore;
  final String outcome; // Win / Lose / Pending
  final String gracePrediction;
  final double graceOdds;
  final double graceConfidence;

  Match({
    required this.name,
    required this.league,
    required this.homeTeam,
    required this.awayTeam,
    required this.kickoff,
    required this.prediction,
    required this.odds,
    required this.confidence,
    required this.confirmed,
    required this.homeScore,
    required this.awayScore,
    required this.outcome,
    required this.gracePrediction,
    required this.graceOdds,
    required this.graceConfidence,
  });

  /// The pick shown for the selected rule. Ben is the default, always.
  String pickFor(String rule) =>
      rule == 'grace' && gracePrediction.isNotEmpty ? gracePrediction : prediction;

  double oddsFor(String rule) =>
      rule == 'grace' && graceOdds > 1.0 ? graceOdds : odds;

  double confidenceFor(String rule) =>
      rule == 'grace' && graceOdds > 1.0 ? graceConfidence : confidence;

  String get day => kickoff.length >= 10 ? kickoff.substring(0, 10) : kickoff;

  /// The server stores kickoff in the site's own timezone, so the clock is
  /// shown exactly as stored.
  String get time => kickoff.length >= 16 ? kickoff.substring(11, 16) : '';

  bool get finished => confirmed;

  factory Match.fromJson(Map<String, dynamic> json) => Match(
        name: _str(json['name']),
        league: _str(json['league']),
        homeTeam: _str(json['home_team']),
        awayTeam: _str(json['away_team']),
        kickoff: _str(json['kickoff']),
        prediction: _str(json['prediction']),
        odds: _num(json['odds']),
        confidence: _num(json['confidence']),
        confirmed: json['result_confirmed'] == 1 ||
            json['result_confirmed'] == true,
        homeScore: _intOrNull(json['home_score']),
        awayScore: _intOrNull(json['away_score']),
        outcome: _str(json['outcome']),
        gracePrediction: _str(json['grace_prediction']),
        graceOdds: _num(json['grace_odds']),
        graceConfidence: _num(json['grace_confidence']),
      );
}

class SlipLeg {
  final String league;
  final String homeTeam;
  final String awayTeam;
  final String prediction;
  final double odds;
  final String kickoff;

  SlipLeg({
    required this.league,
    required this.homeTeam,
    required this.awayTeam,
    required this.prediction,
    required this.odds,
    required this.kickoff,
  });

  String get time => kickoff.length >= 16 ? kickoff.substring(11, 16) : '';

  factory SlipLeg.fromJson(Map<String, dynamic> json) => SlipLeg(
        league: _str(json['league']),
        homeTeam: _str(json['home_team']),
        awayTeam: _str(json['away_team']),
        prediction: _str(json['prediction']),
        odds: _num(json['odds']),
        kickoff: _str(json['kickoff']),
      );
}

class Slip {
  final double odds;
  final bool? won; // null while pending
  final List<SlipLeg> legs;

  Slip({required this.odds, required this.won, required this.legs});

  factory Slip.fromJson(Map<String, dynamic> json) => Slip(
        odds: _num(json['odds']),
        won: json['won'] == null ? null : json['won'] == true,
        legs: ((json['legs'] as List?) ?? const [])
            .map((e) => SlipLeg.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

class SlipGroup {
  final double target;
  final List<Slip> slips;

  SlipGroup({required this.target, required this.slips});

  factory SlipGroup.fromJson(Map<String, dynamic> json) => SlipGroup(
        target: _num(json['target']),
        slips: ((json['slips'] as List?) ?? const [])
            .map((e) => Slip.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

class SlipDay {
  final String date;
  final int matches;
  final List<SlipGroup> groups;
  final List<Slip> risky;

  SlipDay({
    required this.date,
    required this.matches,
    required this.groups,
    required this.risky,
  });

  factory SlipDay.fromJson(Map<String, dynamic> json) => SlipDay(
        date: _str(json['date']),
        matches: _intOrNull(json['matches']) ?? 0,
        groups: ((json['groups'] as List?) ?? const [])
            .map((e) => SlipGroup.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        risky: ((json['risky'] as List?) ?? const [])
            .map((e) => Slip.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );

  SlipGroup? groupFor(double target) {
    for (final group in groups) {
      if (group.target == target) return group;
    }
    return null;
  }
}

// ---- tolerant converters: the server sends numbers as strings sometimes ----

String _str(Object? value) => value == null ? '' : value.toString();

double _num(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(_str(value)) ?? 0;
}

int? _intOrNull(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(_str(value));
}
