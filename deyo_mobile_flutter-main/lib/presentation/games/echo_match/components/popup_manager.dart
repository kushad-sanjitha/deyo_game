import 'package:deyo_mobile/presentation/games/echo_match/providers/single_game_session_provider.dart';

class GamePopupManager {
  GamePopupType? _activePopup;
  GamePopupType? get activePopup => _activePopup;

  void show(GamePopupType type) {
    _activePopup = type;
  }

  void hide() {
    _activePopup = null;
  }
}
