import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../models/consultation_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/consultation_provider.dart';
import '../../utils/app_theme.dart';

class ConsultationsScreen extends StatefulWidget {
  const ConsultationsScreen({super.key});

  @override
  State<ConsultationsScreen> createState() => _ConsultationsScreenState();
}

class _ConsultationsScreenState extends State<ConsultationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().user?.uid ?? '';
      context.read<ConsultationProvider>().load(uid);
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
        title: Text(s.consultationsTitle),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: Colors.white,
          tabs: [
            Tab(text: s.professorsTab),
            Tab(text: s.mySignupsTab),
          ],
        ),
      ),
      body: Consumer<ConsultationProvider>(
        builder: (context, cons, _) {
          if (cons.isLoading) return const Center(child: CircularProgressIndicator());
          if (cons.error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 52, color: AppTheme.error),
                    const SizedBox(height: 12),
                    Text(cons.error!,
                        style: const TextStyle(color: AppTheme.error),
                        textAlign: TextAlign.center),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () {
                        final uid = context.read<AuthProvider>().user?.uid ?? '';
                        context.read<ConsultationProvider>().load(uid);
                      },
                      icon: const Icon(Icons.refresh),
                      label: Text(s.retry),
                    ),
                  ],
                ),
              ),
            );
          }
          return TabBarView(
            controller: _tabController,
            children: [
              _ProfessorsTab(tabController: _tabController),
              _MySignupsTab(),
            ],
          );
        },
      ),
    );
  }
}

class _ProfessorsTab extends StatelessWidget {
  final TabController tabController;
  const _ProfessorsTab({required this.tabController});

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Consumer<ConsultationProvider>(
      builder: (context, cons, _) {
        if (cons.professors.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.school_outlined,
                    size: 56, color: AppTheme.textSecondary.withValues(alpha: 0.4)),
                const SizedBox(height: 12),
                Text(s.noConsultations,
                    style: const TextStyle(color: AppTheme.textSecondary)),
                const SizedBox(height: 6),
                Text(s.noConsultationsHint,
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                    textAlign: TextAlign.center),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: () async {
            final uid = context.read<AuthProvider>().user?.uid ?? '';
            await context.read<ConsultationProvider>().load(uid);
          },
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: cons.professors.length,
            itemBuilder: (context, i) =>
                _ProfessorCard(professor: cons.professors[i]),
          ),
        );
      },
    );
  }
}

class _ProfessorCard extends StatelessWidget {
  final ProfessorModel professor;
  const _ProfessorCard({required this.professor});

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final initial = professor.name.split(' ').last.isNotEmpty
        ? professor.name.split(' ').last[0]
        : 'П';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ExpansionTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: CircleAvatar(
          backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
          child: Text(initial,
              style: const TextStyle(
                  color: AppTheme.primary, fontWeight: FontWeight.w700, fontSize: 16)),
        ),
        title: Text(professor.name,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        subtitle: Text('${professor.title} · ${professor.office}',
            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
        childrenPadding: const EdgeInsets.only(bottom: 8),
        children: [
          if (professor.email.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  const Icon(Icons.email_outlined,
                      size: 14, color: AppTheme.textSecondary),
                  const SizedBox(width: 6),
                  Text(professor.email,
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textSecondary)),
                ],
              ),
            ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(s.consultationSlots,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary)),
            ),
          ),
          const SizedBox(height: 6),
          ...professor.slots.map((slot) =>
              _SlotRow(professor: professor, slot: slot)),
        ],
      ),
    );
  }
}

class _SlotRow extends StatefulWidget {
  final ProfessorModel professor;
  final ConsultationSlot slot;
  const _SlotRow({required this.professor, required this.slot});

  @override
  State<_SlotRow> createState() => _SlotRowState();
}

class _SlotRowState extends State<_SlotRow> {
  bool _isProcessing = false;

  Future<void> _signUp(BuildContext context, AppStrings s) async {
    final user = context.read<AuthProvider>().user!;
    setState(() => _isProcessing = true);
    final success = await context.read<ConsultationProvider>().signUp(
          slotId: widget.slot.id,
          professorId: widget.professor.id,
          professorName: widget.professor.name,
          studentId: user.uid,
          studentName: user.fullName,
          day: widget.slot.day,
          time: widget.slot.time,
          room: widget.slot.room,
        );
    setState(() => _isProcessing = false);
    if (!context.mounted) return;
    final msg = success
        ? s.signUpSuccess(widget.professor.name)
        : context.read<ConsultationProvider>().error ?? 'Error';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: success ? Colors.green : AppTheme.error,
    ));
  }

  Future<void> _cancel(BuildContext context, AppStrings s) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.cancelSignupTitle),
        content: Text(s.cancelSignupMsg),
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
    if (confirm != true || !context.mounted) return;
    setState(() => _isProcessing = true);
    final uid = context.read<AuthProvider>().user?.uid ?? '';
    await context.read<ConsultationProvider>().cancelSignup(widget.slot.id, uid);
    if (mounted) setState(() => _isProcessing = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Consumer<ConsultationProvider>(
      builder: (context, cons, _) {
        final isSignedUp = cons.isSignedUp(widget.slot.id);
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isSignedUp
                  ? Colors.green.withValues(alpha: 0.07)
                  : AppTheme.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSignedUp
                    ? Colors.green.withValues(alpha: 0.35)
                    : AppTheme.divider,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const Icon(Icons.calendar_today_outlined,
                            size: 13, color: AppTheme.textSecondary),
                        const SizedBox(width: 5),
                        Text(widget.slot.day,
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w600)),
                      ]),
                      const SizedBox(height: 3),
                      Row(children: [
                        const Icon(Icons.access_time_outlined,
                            size: 13, color: AppTheme.textSecondary),
                        const SizedBox(width: 5),
                        Text(widget.slot.time,
                            style: const TextStyle(
                                fontSize: 12, color: AppTheme.textSecondary)),
                      ]),
                      const SizedBox(height: 2),
                      Row(children: [
                        const Icon(Icons.room_outlined,
                            size: 13, color: AppTheme.textSecondary),
                        const SizedBox(width: 5),
                        Text(widget.slot.room,
                            style: const TextStyle(
                                fontSize: 12, color: AppTheme.textSecondary)),
                      ]),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _isProcessing
                    ? const SizedBox(
                        width: 22, height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : isSignedUp
                        ? OutlinedButton(
                            onPressed: () => _cancel(context, s),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.error,
                              side: const BorderSide(color: AppTheme.error),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              textStyle: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                            child: Text(s.cancel),
                          )
                        : FilledButton(
                            onPressed: () => _signUp(context, s),
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              textStyle: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                            child: Text(s.signUpBtn),
                          ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MySignupsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Consumer<ConsultationProvider>(
      builder: (context, cons, _) {
        final signups = <({ProfessorModel professor, ConsultationSlot slot})>[];
        for (final prof in cons.professors) {
          for (final slot in prof.slots) {
            if (cons.isSignedUp(slot.id)) {
              signups.add((professor: prof, slot: slot));
            }
          }
        }

        if (signups.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.event_available_outlined,
                    size: 56, color: AppTheme.textSecondary.withValues(alpha: 0.4)),
                const SizedBox(height: 12),
                Text(s.noActiveSignups,
                    style: const TextStyle(color: AppTheme.textSecondary)),
                const SizedBox(height: 6),
                Text(s.noSignupsHint,
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                    textAlign: TextAlign.center),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: signups.length,
          itemBuilder: (context, i) {
            final prof = signups[i].professor;
            final slot = signups[i].slot;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.person_outline,
                            color: AppTheme.primary, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(prof.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 14)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(s.registeredBadge,
                              style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.green,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('${prof.title} · ${prof.office}',
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                    const Divider(height: 14),
                    Row(children: [
                      const Icon(Icons.calendar_today_outlined,
                          size: 14, color: AppTheme.textSecondary),
                      const SizedBox(width: 6),
                      Text(slot.day,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w500)),
                    ]),
                    const SizedBox(height: 3),
                    Row(children: [
                      const Icon(Icons.access_time_outlined,
                          size: 14, color: AppTheme.textSecondary),
                      const SizedBox(width: 6),
                      Text(slot.time,
                          style: const TextStyle(
                              fontSize: 13, color: AppTheme.textSecondary)),
                    ]),
                    const SizedBox(height: 3),
                    Row(children: [
                      const Icon(Icons.room_outlined,
                          size: 14, color: AppTheme.textSecondary),
                      const SizedBox(width: 6),
                      Text(slot.room,
                          style: const TextStyle(
                              fontSize: 13, color: AppTheme.textSecondary)),
                    ]),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
