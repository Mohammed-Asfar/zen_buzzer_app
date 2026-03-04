/// App-wide constants for ZenBuzzer.
class AppConstants {
  AppConstants._();

  static const String appName = 'ZenBuzzer';
  static const String appId = 'com.zenith.buzzer';

  // Server
  static const int serverPort = 3000;

  // Validation
  static const int maxTeamNameLength = 30;

  // Timer
  static const int defaultTimerDuration = 30; // seconds

  // WebSocket message types
  static const String wsJoin = 'join';
  static const String wsBuzz = 'buzz';
  static const String wsStateUpdate = 'state_update';
  static const String wsRankUpdate = 'rank_update';
  static const String wsPlayerListUpdate = 'player_list_update';
  static const String wsNameChangeRequest = 'name_change_request';
  static const String wsNameChangeResponse = 'name_change_response';
  static const String wsJoinResponse = 'join_response';
  static const String wsError = 'error';
  static const String wsBuzzConfirm = 'buzz_confirm';
  static const String wsRoundStateChange = 'round_state_change';
  static const String wsKicked = 'kicked';
  static const String wsTimerUpdate = 'timer_update';
}
