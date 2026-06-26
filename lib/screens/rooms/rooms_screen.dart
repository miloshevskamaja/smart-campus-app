import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../providers/room_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/room_card.dart';

class RoomsScreen extends StatefulWidget {
  const RoomsScreen({super.key});

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().user?.uid ?? '';
      context.read<RoomProvider>().loadRooms();
      context.read<RoomProvider>().loadUserReservations(uid);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.roomsTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: Colors.white,
          tabs: [
            Tab(text: s.roomsTab),
            Tab(text: s.myReservationsTab),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _RoomsListTab(),
          _MyReservationsTab(),
        ],
      ),
    );
  }
}

class _RoomsListTab extends StatefulWidget {
  @override
  State<_RoomsListTab> createState() => _RoomsListTabState();
}

class _RoomsListTabState extends State<_RoomsListTab> {
  String _filterType = 'all';

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final types = s.roomTypeFilters;
    return Consumer<RoomProvider>(
      builder: (context, rooms, _) {
        if (rooms.isLoading && rooms.rooms.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        final filtered = _filterType == 'all'
            ? rooms.rooms
            : rooms.rooms.where((r) => r.type == _filterType).toList();

        return Column(
          children: [
            Container(
              height: 48,
              color: Colors.white,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                children: types.entries
                    .map((e) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(e.value),
                            selected: _filterType == e.key,
                            onSelected: (sel) {
                              if (sel) setState(() => _filterType = e.key);
                            },
                            selectedColor: AppTheme.primary.withValues(alpha: 0.15),
                            labelStyle: TextStyle(
                              color: _filterType == e.key
                                  ? AppTheme.primary
                                  : AppTheme.textSecondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ))
                    .toList(),
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? Center(child: Text(s.noRoomsInCategory))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) => RoomCard(
                        room: filtered[i],
                        onReserve: () =>
                            context.push('/room-reservation', extra: filtered[i]),
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _MyReservationsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Consumer<RoomProvider>(
      builder: (context, rooms, _) {
        if (rooms.userReservations.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.event_available_outlined,
                    size: 56, color: AppTheme.textSecondary.withValues(alpha: 0.4)),
                const SizedBox(height: 12),
                Text(s.noActiveReservations,
                    style: const TextStyle(color: AppTheme.textSecondary)),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: rooms.userReservations.length,
          itemBuilder: (context, i) {
            final res = rooms.userReservations[i];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.meeting_room_outlined,
                            color: AppTheme.primary, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(res.roomName,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 15)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: AppTheme.error, size: 20),
                          onPressed: () => _confirmCancel(context, res.id, s),
                          tooltip: s.cancel,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _row(Icons.calendar_today_outlined,
                        '${res.date.day}.${res.date.month}.${res.date.year}'),
                    _row(Icons.access_time_outlined, '${res.startTime} – ${res.endTime}'),
                    _row(Icons.info_outline, res.purpose),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _row(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppTheme.textSecondary),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context, String id, AppStrings s) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.cancelReservationTitle),
        content: Text(s.cancelReservationMsg),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false), child: Text(s.no)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.yesCancelBtn,
                style: const TextStyle(color: AppTheme.error)),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      final uid = context.read<AuthProvider>().user?.uid ?? '';
      await context.read<RoomProvider>().cancelReservation(id, uid);
    }
  }
}
