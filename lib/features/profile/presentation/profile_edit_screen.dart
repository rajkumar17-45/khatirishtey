import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/localization/localization_extension.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_state_widgets.dart';
import '../../../core/widgets/app_text_field.dart';
import '../data/profile_repository.dart';
import '../domain/profile_models.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late Future<ProfileModel> _profile;
  final _name = TextEditingController();
  final _village = TextEditingController();
  final _city = TextEditingController();
  final _occupation = TextEditingController();
  final _education = TextEditingController();
  final _height = TextEditingController();
  bool _loading = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _profile = context.read<ProfileRepository>().getProfile();
  }

  @override
  void dispose() {
    _name.dispose();
    _village.dispose();
    _city.dispose();
    _occupation.dispose();
    _education.dispose();
    _height.dispose();
    super.dispose();
  }

  void _fill(ProfileModel profile) {
    if (_initialized) return;
    _initialized = true;
    _name.text = profile.name;
    _village.text = profile.village;
    _city.text = profile.city ?? '';
    _occupation.text = profile.occupation ?? '';
    _education.text = profile.education ?? '';
    _height.text = profile.height ?? '';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<ProfileRepository>().updateProfile({
        'name': _name.text.trim(),
        'village': _village.text.trim(),
        'city': _city.text.trim(),
        'occupation': _occupation.text.trim(),
        'education': _education.text.trim(),
        'height': _height.text.trim(),
      });
      if (!mounted) return;
      setState(() => _loading = false);
      messenger.showSnackBar(
        SnackBar(content: Text(context.tr('profile_saved'))),
      );
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      messenger.showSnackBar(
        SnackBar(content: Text(context.tr('setting_update_failed'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('edit_profile'))),
      body: FutureBuilder<ProfileModel>(
        future: _profile,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const AppLoading();
          }
          if (snapshot.hasError) {
            return AppErrorState(
              message: context.tr('profile_load_failed'),
              onRetry: () => setState(
                () => _profile = context.read<ProfileRepository>().getProfile(),
              ),
            );
          }
          _fill(snapshot.data!);
          final editAt = snapshot.data!.profileEditAt;
          final canEdit =
              editAt == null || DateTime.now().difference(editAt).inHours >= 24;
          if (!canEdit) {
            final remaining = 24 - DateTime.now().difference(editAt).inHours;
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.schedule_rounded, size: 44),
                    const SizedBox(height: 14),
                    Text(
                      context.tr('profile_edit_locked'),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.tr(
                        'profile_edit_remaining',
                        params: {'hours': '$remaining'},
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
              children: [
                AppTextField(
                  controller: _name,
                  label: context.tr('name'),
                  prefix: const Icon(Icons.person_outline_rounded),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? context.tr('name_required')
                      : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _village,
                  label: context.tr('village'),
                  prefix: const Icon(Icons.home_outlined),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _city,
                  label: context.tr('city'),
                  prefix: const Icon(Icons.location_city_outlined),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _occupation,
                  label: context.tr('occupation'),
                  prefix: const Icon(Icons.work_outline_rounded),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _education,
                  label: context.tr('education'),
                  prefix: const Icon(Icons.school_outlined),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _height,
                  label: context.tr('height'),
                  prefix: const Icon(Icons.straighten_rounded),
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: context.tr('save_changes'),
                  loading: _loading,
                  onPressed: _save,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
