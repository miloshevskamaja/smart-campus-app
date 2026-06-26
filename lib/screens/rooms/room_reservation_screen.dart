import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../models/room_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/room_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class RoomReservationScreen extends StatefulWidget {
  final RoomModel room;
  const RoomReservationScreen({super.key, required this.room});

  @override
  State<RoomReservationScreen> createState() => _RoomReservationScreenState();
}

class _RoomReservationScreenState extends State<RoomReservationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _purposeController = TextEditingController();
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String _startTime = '09:00';
  String _endTime = '10:00';

  static const _timeSlots = [
    '08:00', '09:00', '10:00', '11:00', '12:00',
    '13:00', '14:00', '15:00', '16:00', '17:00', '18:00',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RoomProvider>().loadReservationsForRoom(
            roomId: widget.room.id,
            date: _selectedDate,
          );
    });
  }

  @override
  void dispose() {
    _purposeController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(AppStrings s) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      locale: Locale(s.dateLocale),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      if (mounted) {
        context.read<RoomProvider>().loadReservationsForRoom(
              roomId: widget.room.id,
              date: picked,
            );
      }
    }
  }

  Future<void> _reserve(AppStrings s) async {
    if (!_formKey.currentState!.validate()) return;
    if (_startTime.compareTo(_endTime) >= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.startBeforeEnd)),
      );
      return;
    }
    final user = context.read<AuthProvider>().user!;
    final success = await context.read<RoomProvider>().createReservation(
      roomId: widget.room.id,
      roomName: widget.room.name,
      userId: user.uid,
      userName: user.fullName,
      date: _selectedDate,
      startTime: _startTime,
      endTime: _endTime,
      purpose: _purposeController.text.trim(),
    );
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.reservationSuccess), backgroundColor: Colors.green),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.reserveTitle(widget.room.name)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildRoomInfo(s),
              const SizedBox(height: 24),
              _buildDatePicker(s),
              const SizedBox(height: 20),
              _buildExistingReservations(s),
              const SizedBox(height: 20),
              _buildTimePickers(s),
              const SizedBox(height: 20),
              CustomTextField(
                label: s.purposeLabel,
                hint: s.purposeHint,
                controller: _purposeController,
                prefixIcon: Icons.info_outline,
                maxLines: 2,
                validator: (v) => (v == null || v.isEmpty) ? s.purposeRequired : null,
              ),
              const SizedBox(height: 28),
              Consumer<RoomProvider>(
                builder: (context, rooms, _) {
                  if (rooms.error != null) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(rooms.error!,
                          style: const TextStyle(color: AppTheme.error)),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              Consumer<RoomProvider>(
                builder: (context, rooms, _) => PrimaryButton(
                  label: s.confirmReservation,
                  isLoading: rooms.isLoading,
                  onPressed: () => _reserve(s),
                  icon: Icons.check_circle_outline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoomInfo(AppStrings s) {
    final room = widget.room;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, AppTheme.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.meeting_room_outlined, color: Colors.white, size: 36),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(room.name,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                Text(
                  '${room.building} · ${s.roomTypeLabel(room.type)} · ${room.capacity} ${s.seats}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker(AppStrings s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.dateLabel,
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => _pickDate(s),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.divider),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    color: AppTheme.primary, size: 20),
                const SizedBox(width: 12),
                Text(
                  DateFormat('EEEE, d MMMM yyyy', s.dateLocale).format(_selectedDate),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                ),
                const Spacer(),
                const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExistingReservations(AppStrings s) {
    return Consumer<RoomProvider>(
      builder: (context, rooms, _) {
        final existing = rooms.currentRoomReservations;
        if (existing.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle_outline, color: Colors.green, size: 18),
                const SizedBox(width: 8),
                Text(s.roomFreeOnDay,
                    style: const TextStyle(color: Colors.green, fontSize: 13)),
              ],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.existingReservations,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary)),
            const SizedBox(height: 8),
            ...existing.map((r) => Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.error.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.error.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.block, size: 14, color: AppTheme.error),
                      const SizedBox(width: 8),
                      Text('${r.startTime} – ${r.endTime}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(width: 8),
                      Text(s.occupied,
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.error,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                )),
          ],
        );
      },
    );
  }

  Widget _buildTimePickers(AppStrings s) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.startTimeLabel,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary)),
              const SizedBox(height: 8),
              _TimeDropdown(
                value: _startTime,
                slots: _timeSlots,
                takenSlots: const {},
                onChanged: (v) => setState(() => _startTime = v),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        const Padding(
          padding: EdgeInsets.only(top: 22),
          child: Text('–', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.endTimeLabel,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary)),
              const SizedBox(height: 8),
              _TimeDropdown(
                value: _endTime,
                slots: _timeSlots
                    .where((t) => t.compareTo(_startTime) > 0)
                    .toList(),
                takenSlots: const {},
                onChanged: (v) => setState(() => _endTime = v),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TimeDropdown extends StatelessWidget {
  final String value;
  final List<String> slots;
  final Set<String> takenSlots;
  final void Function(String) onChanged;

  const _TimeDropdown({
    required this.value,
    required this.slots,
    required this.takenSlots,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final actualValue =
        slots.contains(value) ? value : (slots.isNotEmpty ? slots.first : value);
    return DropdownButtonFormField<String>(
      initialValue: actualValue,
      decoration: const InputDecoration(
        prefixIcon: Icon(Icons.access_time_outlined),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      items: slots
          .map((t) => DropdownMenuItem(
                value: t,
                child: Text(t,
                    style: TextStyle(
                      color: takenSlots.contains(t)
                          ? AppTheme.error
                          : AppTheme.textPrimary,
                      fontWeight: FontWeight.w500,
                    )),
              ))
          .toList(),
      onChanged: (v) { if (v != null) onChanged(v); },
    );
  }
}
