import 'package:netsales/core/constants/api_constants.dart';
import 'package:netsales/core/models/api_response.dart';
import 'package:netsales/core/services/api_service.dart';
import 'package:netsales/features/wallet/data/datasources/network_wallet_remote_data_source.dart';
import 'package:netsales/features/wallet/data/models/network_wallet_log_model.dart';
import 'package:netsales/features/wallet/data/models/network_wallet_model.dart';

/// تطبيق مصدر البيانات البعيد لمحفظة مزود الشبكة
class NetworkWalletRemoteDataSourceImpl
    implements NetworkWalletRemoteDataSource {
  final ApiService _apiService;

  NetworkWalletRemoteDataSourceImpl([ApiService? apiService])
    : _apiService = apiService ?? ApiService.instance;

  @override
  Future<ApiResponse<NetworkWalletModel>> getWalletByNetworkId(
    int networkId,
  ) {
    return _apiService.get<NetworkWalletModel>(
      ApiConstants.networkWalletByNetwork(networkId),
      fromJson: (data) =>
          NetworkWalletModel.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<ApiResponse<NetworkWalletModel>> getWalletById(int walletId) {
    return _apiService.get<NetworkWalletModel>(
      ApiConstants.networkWallet(walletId),
      fromJson: (data) =>
          NetworkWalletModel.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<ApiResponse<List<NetworkWalletLogModel>>> getWalletLogs(
    int walletId, {
    Map<String, dynamic>? query,
  }) {
    return _apiService.get<List<NetworkWalletLogModel>>(
      ApiConstants.networkWalletLogs(walletId),
      queryParameters: query,
      fromJson: (data) {
        if (data is List) {
          return data
              .map(
                (item) => NetworkWalletLogModel.fromJson(
                  item as Map<String, dynamic>,
                ),
              )
              .toList();
        }
        return [];
      },
    );
  }
}
