import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/event_card.dart';
import '../../widgets/schedule_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  void _loadData() {
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      context.read<EventProvider>().load();
      context.read<ScheduleProvider>().load(program: user.program, year: user.year);
    }
  }

  String _greeting(AppStrings s) {
    final h = DateTime.now().hour;
    if (h < 12) return s.greetingMorning;
    if (h < 17) return s.greetingAfternoon;
    return s.greetingEvening;
  }

  // Returns Macedonian day name (used as Firestore key)
  String _todayDayMk() {
    const days = ['Недела', 'Понеделник', 'Вторник', 'Среда', 'Четврток', 'Петок', 'Сабота'];
    return days[DateTime.now().weekday % 7];
  }

  // Returns localized day name for display
  String _todayDayDisplay(AppStrings s) {
    final mkDays = ['Недела', 'Понеделник', 'Вторник', 'Среда', 'Четврток', 'Петок', 'Сабота'];
    final enDays = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
    final idx = DateTime.now().weekday % 7;
    return s.daysDisplay.isEmpty ? mkDays[idx] : enDays[idx];
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(s),
          SliverToBoxAdapter(child: _buildQuickActions(s)),
          SliverToBoxAdapter(child: _buildTodaySchedule(s)),
          SliverToBoxAdapter(child: _buildUpcomingEvents(s)),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  Widget _buildAppBar(AppStrings s) {
    return SliverAppBar(
      expandedHeight: 160,
      floating: false,
      pinned: true,
      backgroundColor: AppTheme.primary,
      actions: [
        IconButton(
          icon: const Icon(Icons.language, color: Colors.white),
          tooltip: s.language,
          onPressed: () => context.read<LocaleProvider>().toggleLocale(),
        ),
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: Colors.white),
          onPressed: () => context.go('/events'),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppTheme.primaryDark, AppTheme.primary, AppTheme.primaryLight],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Consumer<AuthProvider>(
                builder: (context, auth, _) {
                  final user = auth.user;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${_greeting(s)},',
                                    style: const TextStyle(color: Colors.white70, fontSize: 14)),
                                Text(
                                  user?.fullName.split(' ').first ?? s.student,
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => context.go('/profile'),
                            child: CircleAvatar(
                              radius: 22,
                              backgroundColor: Colors.white24,
                              child: Text(
                                user?.fullName.isNotEmpty == true
                                    ? user!.fullName[0].toUpperCase()
                                    : 'С',
                                style: const TextStyle(
                                    color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (user != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                              color: Colors.white24, borderRadius: BorderRadius.circular(20)),
                          child: Text(
                            '${user.program} · ${user.year} ${s.yearSuffix} · ${DateFormat('d MMM').format(DateTime.now())}',
                            style: const TextStyle(color: Colors.white, fontSize: 11),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions(AppStrings s) {
    final actions = [
      _QuickAction(icon: Icons.qr_code_scanner, label: s.qrCheckin, color: const Color(0xFF7B1FA2), onTap: () => context.push('/qr')),
      _QuickAction(icon: Icons.meeting_room_outlined, label: s.reserveBtn, color: const Color(0xFF1565C0), onTap: () => context.push('/rooms')),
      _QuickAction(icon: Icons.map_outlined, label: s.navMap, color: const Color(0xFF2E7D32), onTap: () => context.go('/map')),
      _QuickAction(icon: Icons.calendar_today, label: s.navSchedule, color: const Color(0xFFE65100), onTap: () => context.go('/schedule')),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.quickAccess,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          const SizedBox(height: 12),
          Row(
            children: actions
                .map((a) => Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: _QuickActionCard(action: a),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTodaySchedule(AppStrings s) {
    return Consumer<ScheduleProvider>(
      builder: (context, schedule, _) {
        final todayMk = _todayDayMk();
        final todayDisplay = _todayDayDisplay(s);
        final items = schedule.getForDay(todayMk);
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${s.todaySection} · $todayDisplay',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                  TextButton(
                    onPressed: () => context.go('/schedule'),
                    child: Text(s.seeAll),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (schedule.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (items.isEmpty)
                _buildEmptyState(s.noClassesToday, Icons.free_breakfast_outlined)
              else
                ...items.map((item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: ScheduleItem(item: item),
                    )),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUpcomingEvents(AppStrings s) {
    return Consumer<EventProvider>(
      builder: (context, events, _) {
        final upcoming = events.upcomingEvents.take(3).toList();
        return Padding(
          padding: const EdgeInsets.fromLTRB(0, 24, 0, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(s.upcomingEvents,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                    TextButton(
                      onPressed: () => context.go('/events'),
                      child: Text(s.seeAll),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (events.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (upcoming.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildEmptyState(s.noUpcomingEvents, Icons.event_busy),
                )
              else
                ...upcoming.map((e) => EventCard(event: e, onTap: () => context.go('/events'))),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(icon, size: 40, color: AppTheme.textSecondary.withValues(alpha: 0.5)),
          const SizedBox(height: 8),
          Text(message, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
        ],
      ),
    );
  }
}

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, required this.color, required this.onTap});
}

class _QuickActionCard extends StatelessWidget {
  final _QuickAction action;
  const _QuickActionCard({required this.action});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: action.onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: action.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(action.icon, color: action.color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(action.label,
                style: const TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
