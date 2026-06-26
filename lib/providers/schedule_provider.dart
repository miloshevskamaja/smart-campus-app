import 'package:flutter/foundation.dart';
import '../models/class_schedule_model.dart';
import '../services/schedule_service.dart';

class ScheduleProvider extends ChangeNotifier {
  final ScheduleService _service = ScheduleService();

  List<ClassScheduleModel> _schedule = [];
  bool _isLoading = false;
  String? _error;
  String _selectedProgram = '';
  int _selectedYear = 2;

  List<ClassScheduleModel> get schedule => _schedule;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedProgram => _selectedProgram;
  int get selectedYear => _selectedYear;

  List<ClassScheduleModel> getForDay(String day) =>
      _schedule.where((c) => c.dayOfWeek == day).toList()
        ..sort((a, b) => a.startTime.compareTo(b.startTime));

  Future<void> load({required String program, required int year}) async {
    _selectedProgram = program;
    _selectedYear = year;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _schedule = await _service.getSchedule(program: program, year: year);
    } catch (e) {
      _error = 'Неуспешно вчитување на распоредот.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> reload() async {
    if (_selectedProgram.isEmpty) return;
    await load(program: _selectedProgram, year: _selectedYear);
  }
}
