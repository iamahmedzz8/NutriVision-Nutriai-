import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nutrivision/core/di/injection_container.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';
import 'package:nutrivision/features/profile/data/profile_repository.dart';
import 'package:nutrivision/features/profile/presentation/cubit/profile_edit_cubit.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

InputDecoration _profileInputDecoration(
  String label, {
  bool alignLabelWithHint = false,
}) {
  return InputDecoration(
    labelText: label,
    floatingLabelBehavior: FloatingLabelBehavior.always,
    alignLabelWithHint: alignLabelWithHint,
    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
  );
}

class EditProfileScreen extends StatefulWidget {
  final User user;
  final UserProfile? initialProfile;
  const EditProfileScreen({super.key, required this.user, this.initialProfile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _diet;
  late final ProfileEditCubit _cubit;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initialProfile?.name ?? '');
    _diet = TextEditingController(
      text: widget.initialProfile?.dietaryPreferences.join(', ') ?? '',
    );
    _cubit = ProfileEditCubit(
      repository: sl<ProfileRepository>(),
      user: widget.user,
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _diet.dispose();
    _cubit.close();
    super.dispose();
  }

  Future<void> _save() async {
    if (_cubit.state.saving || !_formKey.currentState!.validate()) return;
    final success = await _cubit.save(_name.text, _diet.text.split(','));
    if (!mounted) return;
    if (success) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).profileSaveError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.editProfile)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _name,
              maxLength: 80,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: _profileInputDecoration(l10n.name),
              validator: (value) => value == null || value.trim().isEmpty
                  ? l10n.nameRequired
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: widget.user.email ?? '',
              readOnly: true,
              decoration: _profileInputDecoration(l10n.email),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _diet,
              maxLength: 1200,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: _profileInputDecoration(
                l10n.dietaryPreferences,
                alignLabelWithHint: true,
              ),
              validator: (value) {
                final entries = (value ?? '')
                    .split(',')
                    .map((e) => e.trim())
                    .where((e) => e.isNotEmpty)
                    .toList();
                if (entries.length > 20 || entries.any((e) => e.length > 60)) {
                  return l10n.profileSaveError;
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            BlocBuilder<ProfileEditCubit, ProfileEditState>(
              bloc: _cubit,
              builder: (context, state) => FilledButton(
                onPressed: state.saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: context.nutriPrimary,
                  foregroundColor: context.nutriOnPrimary,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: state.saving
                    ? CircularProgressIndicator(
                        color: context.nutriOnPrimary,
                      )
                    : Text(l10n.save),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
