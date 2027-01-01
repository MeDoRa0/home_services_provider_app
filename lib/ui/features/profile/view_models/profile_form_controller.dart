import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

import '../../account/view_models/own_account.dart';
import '../../registration/view_models/service_catalog.dart';

enum ProfileProblem { bio, categories, areas }

/// The form starts with the saved profile, so it is read once the profile and
/// the catalog have loaded.
final profileFormProvider =
    NotifierProvider.autoDispose<ProfileFormController, ProfileFormState>(
      ProfileFormController.new,
    );

class ProfileFormState {
  const ProfileFormState({
    required this.bio,
    required this.categoryIds,
    required this.areaIds,
    this.showErrors = false,
    this.isSaving = false,
    this.failure,
  });

  final String bio;
  final Set<String> categoryIds;
  final Set<String> areaIds;
  final bool showErrors;
  final bool isSaving;

  /// Why the last try was not saved.
  final DataFailure? failure;

  /// The first thing that is missing.
  ProfileProblem? get problem {
    if (bio.trim().isEmpty) return ProfileProblem.bio;
    if (categoryIds.isEmpty) return ProfileProblem.categories;
    if (areaIds.isEmpty) return ProfileProblem.areas;
    return null;
  }

  ProfileFormState copyWith({
    String? bio,
    Set<String>? categoryIds,
    Set<String>? areaIds,
    bool? showErrors,
    bool? isSaving,
    DataFailure? Function()? failure,
  }) => ProfileFormState(
    bio: bio ?? this.bio,
    categoryIds: categoryIds ?? this.categoryIds,
    areaIds: areaIds ?? this.areaIds,
    showErrors: showErrors ?? this.showErrors,
    isSaving: isSaving ?? this.isSaving,
    failure: failure == null ? this.failure : failure(),
  );
}

class ProfileFormController extends Notifier<ProfileFormState> {
  @override
  ProfileFormState build() {
    // Only a registered provider can open the form.
    final provider = ref.read(ownAccountProvider).requireValue.provider!;
    final catalog = ref.read(serviceCatalogProvider).requireValue;
    return ProfileFormState(
      bio: provider.bio,
      categoryIds: stillActive(provider.categoryIds, catalog.categories),
      areaIds: stillActive(provider.areaIds, catalog.areas),
    );
  }

  void setBio(String bio) => state = state.copyWith(bio: bio);

  void setCategories(Set<String> ids) =>
      state = state.copyWith(categoryIds: ids);

  void setAreas(Set<String> ids) => state = state.copyWith(areaIds: ids);

  /// Returns whether the profile is saved.
  Future<bool> save() async {
    if (state.isSaving) return false;
    final isComplete = state.problem == null;
    state = state.copyWith(
      showErrors: !isComplete,
      isSaving: isComplete,
      failure: () => null,
    );
    if (!isComplete) return false;

    DataFailure? failure;
    try {
      await ref
          .read(ownAccountProvider.notifier)
          .updateProfile(
            bio: state.bio.trim(),
            categoryIds: state.categoryIds.toList(),
            areaIds: state.areaIds.toList(),
          );
    } on DataFailure catch (error) {
      failure = error;
    }
    if (ref.mounted) {
      state = state.copyWith(isSaving: false, failure: () => failure);
    }
    return failure == null;
  }
}
