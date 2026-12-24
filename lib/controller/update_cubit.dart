import 'dart:async';
import 'dart:io';

import 'package:tulip/controller/update_state.dart';
import 'package:tulip/core/data/remote/update/update_remote_data_source.dart';
import 'package:tulip/core/models/update_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Watches the Firebase Realtime Database `/update` node for the running
/// platform's minimum version and surfaces [UpdateStatus.updateAvailable]
/// whenever the store has published a newer `version_android`/`version_ios`
/// than the app currently running. [checkForUpdate] is meant to be called
/// once, as early as possible in the app lifecycle (see main.dart).
class UpdateCubit extends Cubit<UpdateState> {
  final UpdateRemoteDataSource _remoteDataSource;
  StreamSubscription<UpdateModel>? _subscription;

  UpdateCubit({UpdateRemoteDataSource? remoteDataSource})
    : _remoteDataSource = remoteDataSource ?? UpdateRemoteDataSourceImpl(),
      super(const UpdateState());

  Future<void> checkForUpdate() async {
    if (state.status != UpdateStatus.initial) return;
    emit(state.copyWith(status: UpdateStatus.checking));

    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;
      emit(state.copyWith(currentVersion: currentVersion));

      try {
        await _remoteDataSource.ensureNodeExists(
          UpdateModel.defaults(currentVersion),
        );
      } catch (error) {
        // Best-effort seed only; a missing node still resolves as "up to
        // date" below rather than blocking startup on a write failure.
        debugPrint('UpdateCubit: failed to seed the /update node — $error');
      }

      await _subscription?.cancel();
      _subscription = _remoteDataSource.listenToUpdateInfo().listen(
        _evaluate,
        onError: (Object error) {
          // Surfaced so a misconfigured Realtime Database (not enabled for
          // this Firebase project, or a stale google-services.json missing
          // the database URL) is visible in the console instead of the
          // update dialog silently never appearing.
          debugPrint('UpdateCubit: /update listener error — $error');
        },
      );
    } catch (error) {
      debugPrint('UpdateCubit: checkForUpdate failed — $error');
      emit(state.copyWith(status: UpdateStatus.upToDate));
    }
  }

  void _evaluate(UpdateModel info) {
    final remoteVersion =
        Platform.isIOS ? info.versionIos : info.versionAndroid;
    final showUpdate =
        Platform.isIOS ? info.showUpdateIos : info.showUpdateAndroid;
    final forceUpdate =
        Platform.isIOS ? info.forceUpdateIos : info.forceUpdateAndroid;

    final isNewer =
        remoteVersion.trim().isNotEmpty &&
        UpdateModel.compareVersions(remoteVersion, state.currentVersion) > 0;

    if (isNewer && showUpdate) {
      emit(
        state.copyWith(
          status: UpdateStatus.updateAvailable,
          info: info,
          isForce: forceUpdate,
        ),
      );
    } else {
      emit(state.copyWith(status: UpdateStatus.upToDate, info: info));
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
