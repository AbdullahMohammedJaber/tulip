import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

class NetworkManager {
  NetworkManager._();

  static final Connectivity _connectivity = Connectivity();

  static Future<bool> hasInternetConnection() async {
    final connectivityResults = await _connectivity.checkConnectivity();

    if (connectivityResults.contains(ConnectivityResult.none)) {
      return false;
    }

    return await InternetConnectionChecker().hasConnection;
  }
}
