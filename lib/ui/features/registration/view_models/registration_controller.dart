import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

import '../../account/view_models/own_account.dart';
import 'service_catalog.dart';

/// The two sides of the ID card. Null until chosen.
typedef IdentityPhotos = ({Uint8List? front, Uint8List? back});

enum RegistrationStep { details, services, identity }

/// What a step still needs.
enum RegistrationProblem { details, categories, areas, identity }

/// The form starts with what the account already has, so it is read once the
/// account and the catalog have loaded.
final registrationProvider =
    NotifierProvider.autoDispose<RegistrationController, RegistrationState>(
      RegistrationController.new,
    );

class RegistrationState {
  const RegistrationState({
    this.step = RegistrationStep.details,
    required this.name,
    required this.bio,
    required this.categoryIds,
    required this.areaIds,
    this.photos = (front: null, back: null),
    this.showErrors = false,
    this.isSending = false,
    this.failure,
  });

  final RegistrationStep step;
  final String name;
  final String bio;
  final Set<String> categoryIds;
  final Set<String> areaIds;
  final IdentityPhotos photos;
  final bool showErrors;
  final bool isSending;

  /// Why the last try was not sent.
  final DataFailure? failure;

  bool get isNameMissing => name.trim().isEmpty;

  bool get isBioMissing => bio.trim().isEmpty;

  /// Null when [step] is complete.
  RegistrationProblem? get problem => switch (step) {
    RegistrationStep.details when isNameMissing || isBioMissing =>
      RegistrationProblem.details,
    RegistrationStep.services when categoryIds.isEmpty =>
      RegistrationProblem.categories,
    RegistrationStep.services when areaIds.isEmpty => RegistrationProblem.areas,
    RegistrationStep.identity
        when photos.front == null || photos.back == null =>
      RegistrationProblem.identity,
    _ => null,
  };

  RegistrationState copyWith({
    RegistrationStep? step,
    String? name,
    String? bio,
    Set<String>? categoryIds,
    Set<String>? areaIds,
    IdentityPhotos? photos,
    bool? showErrors,
    bool? isSending,
    DataFailure? Function()? failure,
  }) => RegistrationState(
    step: step ?? this.step,
    name: name ?? this.name,
    bio: bio ?? this.bio,
    categoryIds: categoryIds ?? this.categoryIds,
    areaIds: areaIds ?? this.areaIds,
    photos: photos ?? this.photos,
    showErrors: showErrors ?? this.showErrors,
    isSending: isSending ?? this.isSending,
    failure: failure == null ? this.failure : failure(),
  );
}

class RegistrationController extends Notifier<RegistrationState> {
  @override
  RegistrationState build() {
    final (:profile, :provider) = ref.read(ownAccountProvider).requireValue;
    final catalog = ref.read(serviceCatalogProvider).requireValue;
    return RegistrationState(
      name: profile?.fullName ?? '',
      bio: provider?.bio ?? '',
      categoryIds: stillActive(
        provider?.categoryIds ?? const [],
        catalog.categories,
      ),
      areaIds: stillActive(provider?.areaIds ?? const [], catalog.areas),
    );
  }

  void setName(String name) => state = state.copyWith(name: name);

  void setBio(String bio) => state = state.copyWith(bio: bio);

  void setCategories(Set<String> ids) =>
      state = state.copyWith(categoryIds: ids);

  void setAreas(Set<String> ids) => state = state.copyWith(areaIds: ids);

  void setPhotos(IdentityPhotos photos) =>
      state = state.copyWith(photos: photos);

  /// Returns to the step before, unless this is the first one.
  void back() {
    if (state.isSending || state.step == RegistrationStep.details) return;
    _goTo(RegistrationStep.values[state.step.index - 1]);
  }

  /// Goes to the next step, or sends the registration from the last one.
  Future<void> next() async {
    if (state.isSending) return;
    if (state.problem != null) {
      state = state.copyWith(showErrors: true, failure: () => null);
    } else if (state.step == RegistrationStep.identity) {
      await _send();
    } else {
      _goTo(RegistrationStep.values[state.step.index + 1]);
    }
  }

  void _goTo(RegistrationStep step) => state = state.copyWith(
    step: step,
    showErrors: false,
    failure: () => null,
  );

  Future<void> _send() async {
    state = state.copyWith(isSending: true, failure: () => null);
    final RegistrationState(:name, :bio, :categoryIds, :areaIds, :photos) =
        state;
    DataFailure? failure;
    try {
      await ref
          .read(ownAccountProvider.notifier)
          .register(
            fullName: name.trim(),
            bio: bio.trim(),
            categoryIds: categoryIds.toList(),
            areaIds: areaIds.toList(),
            idFront: photos.front!,
            idBack: photos.back!,
          );
    } on DataFailure catch (error) {
      failure = error;
    }
    // After success, the waiting screen has replaced the form.
    if (!ref.mounted) return;
    state = state.copyWith(isSending: false, failure: () => failure);
  }
}
