/// Where the app talks to.
///
/// [apiBase] points at the production server. Change it here if the domain
/// ever changes — it is the only place the address appears.
/// It must be https — the Play Store rejects cleartext traffic, and Android 9+
/// blocks it by default.
class Config {
  static const String apiBase = 'https://wakamaria.kodatechnologies.co.tz';

  static const Duration timeout = Duration(seconds: 25);

  /// Both endpoints are allow_guest on the server, so there is no login,
  /// no token and no account anywhere in this app.
  static Uri matches() =>
      Uri.parse('$apiBase/api/method/wakamaria.api.list_matches');

  static Uri slips(String day) => Uri.parse(
      '$apiBase/api/method/wakamaria.api.slips?day=$day');
}
