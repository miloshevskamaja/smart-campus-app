import 'package:flutter/foundation.dart';
import '../models/event_model.dart';
import '../services/event_service.dart';

class EventProvider extends ChangeNotifier {
  final EventService _service = EventService();

  List<EventModel> _events = [];
  bool _isLoading = false;
  String? _error;

  List<EventModel> get events => _events;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<EventModel> get pinnedEvents =>
      _events.where((e) => e.isPinned).toList();

  List<EventModel> get upcomingEvents {
    final now = DateTime.now();
    return _events.where((e) => e.date.isAfter(now)).toList();
  }

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _events = await _service.getEvents();
    } catch (e) {
      _error = 'Неуспешно вчитување на настаните.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
