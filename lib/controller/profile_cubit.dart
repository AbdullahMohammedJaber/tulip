import 'package:tulip/core/mock_data/mock_catalog_repository.dart';
import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/models/user_model.dart';
import 'package:tulip/core/user_case_state/user_case_state.dart';
import 'package:tulip/controller/profile_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final MockCatalogRepository repository;
  UserModel? _mockUser;

  ProfileCubit({required this.repository}) : super(const ProfileState());

  Future<void> loadProfile() async {
    emit(state.copyWith(status: ProfileStatus.loading));
    try {
      final storedUser = AppStorage.user;
      final user =
          storedUser != null
              ? UserModel.fromLoginResponse(storedUser)
              : _mockUser ?? await repository.getProfile();
      _mockUser = user;
      emit(state.copyWith(status: ProfileStatus.success, user: user));
    } catch (_) {
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: 'unable_to_load_profile',
        ),
      );
    }
  }

  void updateProfileImage(String imagePath) {
    final current = state.user;
    if (current == null || imagePath.trim().isEmpty) {
      return;
    }

    final updated = current.copyWith(avatarPath: imagePath.trim());
    _mockUser = updated;
    emit(
      state.copyWith(
        status: ProfileStatus.success,
        user: updated,
        message: 'profile_image_updated',
      ),
    );
  }

  Future<bool> logout() async {
    emit(state.copyWith(isLoggingOut: true));

    final result = await UserCaseState().authUserCase.logout(
      refreshToken: AppStorage.refreshToken ?? '',
    );

    if (result.isSuccess) {
      await AppStorage.logout();
      emit(
        state.copyWith(
          isLoggingOut: false,
          message: result.message?.toString() ?? 'logout_success',
        ),
      );
      return true;
    }

    emit(
      state.copyWith(
        isLoggingOut: false,
        errorMessage:
            result.isNoInternet
                ? 'No Internet Connection'
                : result.message?.toString() ?? 'logout_failed',
      ),
    );
    return false;
  }

  Future<bool> deleteAccount() async {
    emit(state.copyWith(isDeletingAccount: true));

    final result = await UserCaseState().authUserCase.deleteMyAccount();

    if (result.isSuccess) {
      await AppStorage.logout();
      emit(
        state.copyWith(
          isDeletingAccount: false,
          message: result.message?.toString() ?? 'account_deleted_success',
        ),
      );
      return true;
    }

    emit(
      state.copyWith(
        isDeletingAccount: false,
        errorMessage:
            result.isNoInternet
                ? 'No Internet Connection'
                : result.message?.toString() ?? 'delete_account_failed',
      ),
    );
    return false;
  }
}
