import "package:flutter/foundation.dart";

class EventNotifier extends ChangeNotifier {
  void fire() => notifyListeners();
}
