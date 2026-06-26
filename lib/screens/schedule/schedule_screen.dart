import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/schedule_item.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _filterProgram = '';
  int _filterYear = 0;
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    final todayIndex = DateTime.now().weekday - 1;
    _tabController = TabController(
      length: AppConstants.daysOfWeek.length,
      vsync: this,
      initialIndex: todayIndex.clamp(0, 4),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  void _init() {
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      _filterProgram = user.program;
      _filterYear = user.year;
      context.read<ScheduleProvider>().load(program: user.program, year: user.year);
    }
  }

  void _applyFilters() {
    context.read<ScheduleProvider>().load(program: _filterProgram, year: _filterYear);
    setState(() => _showFilters = false);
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
        title: Text(s.scheduleTitle),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list,
                color: _showFilters ? AppTheme.accent : Colors.white),
            onPressed: () => setState(() => _showFilters = !_showFilters),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () => context.read<ScheduleProvider>().reload(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          // Display names are translated; data keys (AppConstants.daysOfWeek) stay Macedonian
          tabs: List.generate(AppConstants.daysOfWeek.length,
              (i) => Tab(text: s.daysDisplay[i].substring(0, 3))),
        ),
      ),
      body: Column(
        children: [
          if (_showFilters) _buildFilterPanel(s),
          Expanded(
            child: Consumer<ScheduleProvider>(
              builder: (context, schedule, _) {
                if (schedule.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (schedule.error != null) {
                  return _buildError(schedule.error!, s);
                }
                return TabBarView(
                  controller: _tabController,
                  children: List.generate(AppConstants.daysOfWeek.length, (i) {
                    final mkDay = AppConstants.daysOfWeek[i]; // Firestore key
                    final displayDay = s.daysDisplay[i];
                    final items = schedule.getForDay(mkDay);
                    if (items.isEmpty) return _buildEmptyDay(displayDay, s);
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      itemCount: items.length,
                      itemBuilder: (context, index) => ScheduleItem(item: items[index]),
                    );
                  }),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPanel(AppStrings s) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.filterByProgram,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _filterProgram.isEmpty ? null : _filterProgram,
            decoration: InputDecoration(
              labelText: s.programLabel,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            items: AppConstants.programs
                .map((p) => DropdownMenuItem(
                      value: p,
                      child: Text(p, style: const TextStyle(fontSize: 13)),
                    ))
                .toList(),
            onChanged: (v) => setState(() => _filterProgram = v ?? ''),
          ),
          const SizedBox(height: 10),
          Row(
            children: AppConstants.years
                .map((y) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('$y ${s.yearSuffix}'),
                        selected: _filterYear == y,
                        onSelected: (sel) { if (sel) setState(() => _filterYear = y); },
                        selectedColor: AppTheme.primary.withValues(alpha: 0.15),
                        labelStyle: TextStyle(
                          color: _filterYear == y ? AppTheme.primary : AppTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _applyFilters,
            style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 42)),
            child: Text(s.apply),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyDay(String displayDay, AppStrings s) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.free_breakfast_outlined,
              size: 56, color: AppTheme.textSecondary.withValues(alpha: 0.4)),
          const SizedBox(height: 12),
          Text(s.noClassesForDay(displayDay),
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 15)),
        ],
      ),
    );
  }

  Widget _buildError(String message, AppStrings s) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: AppTheme.error),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => context.read<ScheduleProvider>().reload(),
            child: Text(s.retry),
          ),
        ],
      ),
    );
  }
}
