import 'package:flutter/foundation.dart';
import '../models/room_model.dart';
import '../services/room_service.dart';

class RoomProvider extends ChangeNotifier {
  final RoomService _service = RoomService();

  List<RoomModel> _rooms = [];
  List<ReservationModel> _currentRoomReservations = [];
  List<ReservationModel> _userReservations = [];
  bool _isLoading = false;
  String? _error;
  String? _successMessage;

  List<RoomModel> get rooms => _rooms;
  List<ReservationModel> get currentRoomReservations => _currentRoomReservations;
  List<ReservationModel> get userReservations => _userReservations;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get successMessage => _successMessage;

  Future<void> loadRooms() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _rooms = await _service.getRooms();
    } catch (e) {
      _error = 'Неуспешно вчитување на просториите.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadReservationsForRoom({
    required String roomId,
    required DateTime date,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      _currentRoomReservations = await _service.getReservationsForRoom(
        roomId: roomId,
        date: date,
      );
    } catch (_) {
      _currentRoomReservations = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadUserReservations(String userId) async {
    try {
      _userReservations = await _service.getUserReservations(userId);
    } catch (e) {
      _userReservations = [];
      _error = 'Грешка при вчитување на резервациите: $e';
    }
    notifyListeners();
  }

  Future<bool> createReservation({
    required String roomId,
    required String roomName,
    required String userId,
    required String userName,
    required DateTime date,
    required String startTime,
    required String endTime,
    required String purpose,
  }) async {
    _isLoading = true;
    _error = null;
    _successMessage = null;
    notifyListeners();
    try {
      await _service.createReservation(
        roomId: roomId,
        roomName: roomName,
        userId: userId,
        userName: userName,
        date: date,
        startTime: startTime,
        endTime: endTime,
        purpose: purpose,
      );
      _successMessage = 'Резервацијата е успешно направена!';
      await loadUserReservations(userId);
      return true;
    } catch (e) {
      _error = 'Неуспешна резервација. Обиди се повторно.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> cancelReservation(String reservationId, String userId) async {
    try {
      await _service.cancelReservation(reservationId);
      _userReservations.removeWhere((r) => r.id == reservationId);
      notifyListeners();
    } catch (_) {}
  }

  void clearMessages() {
    _error = null;
    _successMessage = null;
    notifyListeners();
  }
}
