import 'package:tulip/core/models/update_model.dart';
import 'package:equatable/equatable.dart';

enum UpdateStatus { initial, checking, upToDate, updateAvailable }

class UpdateState extends Equatable {
  final UpdateStatus status;
  final UpdateModel? info;
  final String currentVersion;
  final bool isForce;

  const UpdateState({
    this.status = UpdateStatus.initial,
    this.info,
    this.currentVersion = '',
    this.isForce = false,
  });

  UpdateState copyWith({
    UpdateStatus? status,
    UpdateModel? info,
    String? currentVersion,
    bool? isForce,
  }) {
    return UpdateState(
      status: status ?? this.status,
      info: info ?? this.info,
      currentVersion: currentVersion ?? this.currentVersion,
      isForce: isForce ?? this.isForce,
    );
  }

  @override
  List<Object?> get props => [status, info, currentVersion, isForce];
}
