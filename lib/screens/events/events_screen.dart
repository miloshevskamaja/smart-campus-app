import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../models/event_model.dart';
import '../../providers/event_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/event_card.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  String _selectedCategory = 'all';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EventProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.eventsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () => context.read<EventProvider>().load(),
          ),
        ],
      ),
      body: Consumer<EventProvider>(
        builder: (context, events, _) {
          if (events.isLoading) return const Center(child: CircularProgressIndicator());
          if (events.error != null) return _buildError(events.error!, s);

          final filtered = _selectedCategory == 'all'
              ? events.events
              : events.events.where((e) => e.category == _selectedCategory).toList();

          return Column(
            children: [
              _buildCategoryFilter(s),
              Expanded(
                child: filtered.isEmpty
                    ? _buildEmpty(s)
                    : RefreshIndicator(
                        onRefresh: () => context.read<EventProvider>().load(),
                        child: ListView.builder(
                          padding: const EdgeInsets.only(bottom: 16),
                          itemCount: filtered.length,
                          itemBuilder: (context, i) => EventCard(
                            event: filtered[i],
                            onTap: () => _showEventDetail(context, filtered[i], s),
                          ),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCategoryFilter(AppStrings s) {
    final categories = s.eventCategories;
    return Container(
      height: 48,
      color: Colors.white,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: categories.entries
            .map((e) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(e.value),
                    selected: _selectedCategory == e.key,
                    onSelected: (s) { if (s) setState(() => _selectedCategory = e.key); },
                    selectedColor: AppTheme.primary.withValues(alpha: 0.15),
                    labelStyle: TextStyle(
                      color: _selectedCategory == e.key ? AppTheme.primary : AppTheme.textSecondary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ))
            .toList(),
      ),
    );
  }

  void _showEventDetail(BuildContext context, EventModel event, AppStrings s) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (_, controller) => SingleChildScrollView(
          controller: controller,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                      color: AppTheme.divider, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 20),
              if (event.isPinned)
                Row(children: [
                  const Icon(Icons.push_pin, size: 16, color: AppTheme.accent),
                  const SizedBox(width: 4),
                  Text(s.pinnedNotice,
                      style: const TextStyle(
                          color: AppTheme.accent, fontSize: 12, fontWeight: FontWeight.w600)),
                ]),
              const SizedBox(height: 8),
              Text(event.title,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
              const SizedBox(height: 16),
              _detailRow(Icons.calendar_today_outlined,
                  DateFormat('EEEE, d MMMM yyyy, HH:mm', s.dateLocale).format(event.date)),
              const SizedBox(height: 8),
              _detailRow(Icons.location_on_outlined, event.location),
              const Divider(height: 24),
              Text(event.description,
                  style: const TextStyle(
                      fontSize: 15, color: AppTheme.textPrimary, height: 1.6)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppTheme.primary),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary))),
      ],
    );
  }

  Widget _buildEmpty(AppStrings s) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.event_busy, size: 56, color: AppTheme.textSecondary.withValues(alpha: 0.4)),
          const SizedBox(height: 12),
          Text(s.noEventsInCategory, style: const TextStyle(color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildError(String msg, AppStrings s) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: AppTheme.error),
          const SizedBox(height: 12),
          Text(msg),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => context.read<EventProvider>().load(),
            child: Text(s.retry),
          ),
        ],
      ),
    );
  }
}
