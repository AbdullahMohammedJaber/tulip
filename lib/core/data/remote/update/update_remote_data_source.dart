import 'package:tulip/core/models/update_model.dart';
import 'package:firebase_database/firebase_database.dart';

abstract class UpdateRemoteDataSource {
  /// Live updates of the `/update` node, so a value the store owner changes
  /// in the Firebase console reaches an already-running app immediately.
  Stream<UpdateModel> listenToUpdateInfo();

  /// Seeds `/update` with [defaults] the first time the node doesn't exist
  /// yet (fresh project or a manually-deleted node), so the very first read
  /// never compares against missing data.
  Future<void> ensureNodeExists(UpdateModel defaults);
}

class UpdateRemoteDataSourceImpl implements UpdateRemoteDataSource {
  final DatabaseReference _ref;

  UpdateRemoteDataSourceImpl({DatabaseReference? reference})
    : _ref = reference ?? FirebaseDatabase.instance.ref('update');

  @override
  Stream<UpdateModel> listenToUpdateInfo() {
    return _ref.onValue.map((event) {
      return UpdateModel.fromSnapshot(event.snapshot.value);
    });
  }

  @override
  Future<void> ensureNodeExists(UpdateModel defaults) async {
    final snapshot = await _ref.get();
    if (!snapshot.exists) {
      await _ref.set(defaults.toJson());
    }
  }
}
