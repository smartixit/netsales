import 'package:netsales/core/constants/api_constants.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/services/api_service.dart';
import 'package:netsales/features/workspace/data/datasources/network_workspace_remote_data_source.dart';
import 'package:netsales/features/workspace/data/models/network_workspace_overview_model.dart';

class NetworkWorkspaceRemoteDataSourceImpl
    implements NetworkWorkspaceRemoteDataSource {
  const NetworkWorkspaceRemoteDataSourceImpl();

  @override
  Future<NetworkWorkspaceOverviewModel> getOverview(
    int networkId, {
    required String period,
    String? from,
    String? to,
  }) async {
    final query = <String, dynamic>{
      'period': period,
      if (from != null && from.isNotEmpty) 'from': from,
      if (to != null && to.isNotEmpty) 'to': to,
    };

    final response = await ApiService.instance
        .get<NetworkWorkspaceOverviewModel>(
          ApiConstants.networkWorkspaceOverview(networkId),
          queryParameters: query,
          fromJson: NetworkWorkspaceOverviewModel.fromJson,
        );
    if (!response.success || response.data == null) {
      throw AppException(response.message);
    }
    return response.data!;
  }
}
