import 'dart:convert';
import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../../services/seed_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditing = false;
  bool _isSeeding = false;
  bool _seeded = false;
  bool _isUploadingPhoto = false;
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _studentIdController;
  late String _selectedProgram;
  late int _selectedYear;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user!;
    _nameController = TextEditingController(text: user.fullName);
    _studentIdController = TextEditingController(text: user.studentId);
    _selectedProgram = user.program;
    _selectedYear = user.year;
    _checkSeeded();
  }

  Future<void> _checkSeeded() async {
    final seeded = await SeedService().isSeeded();
    if (mounted) setState(() => _seeded = seeded);
  }

  Future<void> _seedDatabase() async {
    final s = AppStrings.of(context);
    setState(() => _isSeeding = true);
    try {
      await SeedService().seedAll();
      if (mounted) {
        setState(() { _isSeeding = false; _seeded = true; });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.seedSuccess), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        final s2 = AppStrings.of(context);
        setState(() => _isSeeding = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s2.seedError(e)), backgroundColor: AppTheme.error),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _studentIdController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final s = AppStrings.of(context);
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final updated = auth.user!.copyWith(
      fullName: _nameController.text.trim(),
      studentId: _studentIdController.text.trim(),
      program: _selectedProgram,
      year: _selectedYear,
    );
    final success = await auth.updateProfile(updated);
    if (success && mounted) {
      setState(() => _isEditing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.profileSaved), backgroundColor: Colors.green),
      );
    }
  }

  Future<void> _pickImage() async {
    final s = AppStrings.of(context);
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                      color: AppTheme.divider, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 12),
              Text(s.choosePhoto,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined, color: AppTheme.primary),
                title: Text(s.cameraOption),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: AppTheme.primary),
                title: Text(s.galleryOption),
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );
    if (source == null || !mounted) return;
    final xFile = await ImagePicker().pickImage(
      source: source,
      imageQuality: 60,
      maxWidth: 400,
      maxHeight: 400,
    );
    if (xFile == null || !mounted) return;
    final authProvider = context.read<AuthProvider>();
    final bytes = await xFile.readAsBytes();
    if (!mounted) return;
    setState(() => _isUploadingPhoto = true);
    final success = await authProvider.updateProfilePhoto(Uint8List.fromList(bytes));
    if (!mounted) return;
    setState(() => _isUploadingPhoto = false);
    final s2 = AppStrings.of(context);
    final msg = success ? s2.photoSaved : authProvider.errorMessage ?? s2.photoError;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: success ? Colors.green : AppTheme.error,
    ));
  }

  Future<void> _signOut() async {
    final s = AppStrings.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.signOutTitle),
        content: Text(s.signOutMsg),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.signOut, style: const TextStyle(color: AppTheme.error)),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await context.read<AuthProvider>().signOut();
      if (mounted) context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        final user = auth.user;
        if (user == null) return const SizedBox.shrink();
        return Scaffold(
          appBar: AppBar(
            title: Text(s.profileTitle),
            actions: [
              IconButton(
                icon: const Icon(Icons.language, color: Colors.white),
                tooltip: s.language,
                onPressed: () => context.read<LocaleProvider>().toggleLocale(),
              ),
              if (!_isEditing)
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: Colors.white),
                  onPressed: () => setState(() => _isEditing = true),
                  tooltip: s.editTooltip,
                )
              else
                TextButton(
                  onPressed: () => setState(() => _isEditing = false),
                  child: Text(s.cancel, style: const TextStyle(color: Colors.white)),
                ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(user, s),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: _isEditing
                      ? _buildEditForm(auth, s)
                      : _buildViewMode(user, auth, s),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvatarImage(UserModel user) {
    if (user.profileImageBase64 != null) {
      try {
        final bytes = base64Decode(user.profileImageBase64!);
        return Image.memory(
          Uint8List.fromList(bytes),
          width: 88, height: 88, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _avatarFallback(user),
        );
      } catch (_) {
        return _avatarFallback(user);
      }
    }
    if (user.photoUrl != null) {
      return CachedNetworkImage(
        imageUrl: user.photoUrl!,
        width: 88, height: 88, fit: BoxFit.cover,
        placeholder: (_, __) => Container(
          color: Colors.white24,
          child: const Center(child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
        ),
        errorWidget: (_, __, ___) => _avatarFallback(user),
      );
    }
    return _avatarFallback(user);
  }

  Widget _avatarFallback(UserModel user) => Container(
        width: 88, height: 88, color: Colors.white24,
        child: Center(
          child: Text(
            user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : 'С',
            style: const TextStyle(fontSize: 36, color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
      );

  Widget _buildHeader(UserModel user, AppStrings s) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primaryDark, AppTheme.primary],
        ),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              SizedBox(
                width: 88, height: 88,
                child: ClipOval(child: _buildAvatarImage(user)),
              ),
              Positioned(
                bottom: 0, right: 0,
                child: GestureDetector(
                  onTap: _isUploadingPhoto ? null : _pickImage,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.primary, width: 2),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 4)],
                    ),
                    child: _isUploadingPhoto
                        ? const SizedBox(
                            width: 14, height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.camera_alt, size: 14, color: AppTheme.primary),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(user.fullName,
              style: const TextStyle(
                  color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(user.email, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
            child: Text(
              '${s.indexPrefix} ${user.studentId}',
              style: const TextStyle(
                  color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewMode(UserModel user, AuthProvider auth, AppStrings s) {
    return Column(
      children: [
        _InfoCard(
          title: s.academicInfoTitle,
          icon: Icons.school_outlined,
          rows: [
            _InfoRow(label: s.fieldProgram, value: user.program),
            _InfoRow(label: s.fieldYear, value: '${user.year} ${s.yearSuffix}'),
          ],
        ),
        const SizedBox(height: 16),
        _InfoCard(
          title: s.contactInfoTitle,
          icon: Icons.contact_mail_outlined,
          rows: [
            _InfoRow(label: s.fieldEmail, value: user.email),
            _InfoRow(label: s.fieldStudentId, value: user.studentId),
          ],
        ),
        const SizedBox(height: 24),
        _buildActionButtons(s),
        const SizedBox(height: 32),
        if (auth.errorMessage != null)
          Text(auth.errorMessage!, style: const TextStyle(color: AppTheme.error, fontSize: 13)),
      ],
    );
  }

  Widget _buildEditForm(AuthProvider auth, AppStrings s) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.editProfileTitle,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          const SizedBox(height: 20),
          CustomTextField(
            label: s.fieldFullName,
            controller: _nameController,
            prefixIcon: Icons.person_outline,
            validator: (v) => (v == null || v.trim().length < 3) ? s.fullNameEditRequired : null,
          ),
          const SizedBox(height: 14),
          CustomTextField(
            label: s.fieldStudentId,
            controller: _studentIdController,
            prefixIcon: Icons.badge_outlined,
            keyboardType: TextInputType.number,
            validator: (v) => (v == null || v.isEmpty) ? s.studentIdEditRequired : null,
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _selectedProgram,
            decoration: InputDecoration(
              labelText: s.programLabel,
              prefixIcon: const Icon(Icons.school_outlined),
            ),
            items: AppConstants.programs
                .map((p) => DropdownMenuItem(value: p, child: Text(p, style: const TextStyle(fontSize: 13))))
                .toList(),
            onChanged: (v) => setState(() => _selectedProgram = v!),
          ),
          const SizedBox(height: 14),
          Text(s.yearLabel,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
          const SizedBox(height: 8),
          Row(
            children: AppConstants.years
                .map((y) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('$y ${s.yearSuffix}'),
                        selected: _selectedYear == y,
                        onSelected: (sel) { if (sel) setState(() => _selectedYear = y); },
                        selectedColor: AppTheme.primary.withValues(alpha: 0.15),
                        labelStyle: TextStyle(
                          color: _selectedYear == y ? AppTheme.primary : AppTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 28),
          PrimaryButton(
            label: s.saveChanges,
            isLoading: auth.isLoading,
            onPressed: _saveProfile,
            icon: Icons.save_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(AppStrings s) {
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.qr_code_scanner, color: AppTheme.primary),
          title: const Text('QR Check-in'),
          subtitle: Text(s.qrCheckinSubtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/qr'),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          tileColor: Colors.white,
        ),
        const SizedBox(height: 8),
        ListTile(
          leading: const Icon(Icons.meeting_room_outlined, color: AppTheme.primary),
          title: Text(s.myReservationsItem),
          subtitle: Text(s.myReservationsSubtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/rooms'),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          tileColor: Colors.white,
        ),
        if (!_seeded) ...[
          const SizedBox(height: 8),
          ListTile(
            leading: _isSeeding
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.cloud_upload_outlined, color: Colors.teal),
            title: Text(s.seedDatabaseFull,
                style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.w600)),
            subtitle: Text(s.seedSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: _isSeeding ? null : _seedDatabase,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            tileColor: Colors.teal.withValues(alpha: 0.05),
          ),
        ],
        const SizedBox(height: 20),
        ListTile(
          leading: const Icon(Icons.logout, color: AppTheme.error),
          title: Text(s.signOutTitle,
              style: const TextStyle(color: AppTheme.error, fontWeight: FontWeight.w600)),
          onTap: _signOut,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          tileColor: AppTheme.error.withValues(alpha: 0.05),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<_InfoRow> rows;

  const _InfoCard({required this.title, required this.icon, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: AppTheme.primary),
                const SizedBox(width: 8),
                Text(title,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
              ],
            ),
            const Divider(height: 20),
            ...rows.map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 90,
                        child: Text(r.label,
                            style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                      ),
                      Expanded(
                        child: Text(r.value,
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary)),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _InfoRow {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});
}
