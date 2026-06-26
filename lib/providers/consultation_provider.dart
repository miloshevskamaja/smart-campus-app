import 'package:flutter/foundation.dart';
import '../models/consultation_model.dart';
import '../services/consultation_service.dart';

class ConsultationProvider extends ChangeNotifier {
  final _service = ConsultationService();

  List<ProfessorModel> _professors = [];
  Set<String> _signedUpSlotIds = {};
  bool _isLoading = false;
  String? _error;
  String? _successMessage;

  List<ProfessorModel> get professors => _professors;
  Set<String> get signedUpSlotIds => _signedUpSlotIds;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get successMessage => _successMessage;

  bool isSignedUp(String slotId) => _signedUpSlotIds.contains(slotId);

  Future<void> load(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _service.getProfessors(),
        _service.getSignedUpSlots(userId),
      ]);
      _professors = results[0] as List<ProfessorModel>;
      _signedUpSlotIds = results[1] as Set<String>;
    } catch (_) {
      _error = 'Грешка при вчитување на консултациите.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signUp({
    required String slotId,
    required String professorId,
    required String professorName,
    required String studentId,
    required String studentName,
    required String day,
    required String time,
    required String room,
  }) async {
    _error = null;
    _successMessage = null;
    notifyListeners();
    try {
      await _service.signUp(
        slotId: slotId,
        professorId: professorId,
        professorName: professorName,
        studentId: studentId,
        studentName: studentName,
        day: day,
        time: time,
        room: room,
      );
      _signedUpSlotIds = {..._signedUpSlotIds, slotId};
      _successMessage = 'Успешно се пријавивте за консултации!';
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<void> cancelSignup(String slotId, String studentId) async {
    _error = null;
    notifyListeners();
    try {
      await _service.cancelSignup(slotId, studentId);
      _signedUpSlotIds = _signedUpSlotIds.where((id) => id != slotId).toSet();
      notifyListeners();
    } catch (_) {
      _error = 'Грешка при откажување на пријавувањето.';
      notifyListeners();
    }
  }

  void clearMessages() {
    _error = null;
    _successMessage = null;
    notifyListeners();
  }
}
