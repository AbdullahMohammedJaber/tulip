import 'package:tulip/core/data/remote/auth/auth_data_surce.dart';
import 'package:tulip/core/domain/repo/auth/auth_repo.dart';
import 'package:tulip/core/domain/use_case/auth/auth_use_case.dart';
import 'package:tulip/core/server/http_helper.dart';

class UserCaseState {
  final authUserCase = AuthUseCase(
    AuthRepoImpl(AuthDataSurceImpl(HttpClient())),
  );
}
