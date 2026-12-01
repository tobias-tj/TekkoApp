import 'package:dio/dio.dart';
import 'package:tekko/features/api/data/models/create_list_map_dto.dart';
import 'package:tekko/features/api/data/models/get_maps_dto.dart';
import 'package:tekko/features/api/data/models/update_map_dto.dart';
import 'package:tekko/features/core/constants/api_constants.dart';
import 'package:tekko/features/core/errors/app_error_mapper.dart';
import 'package:tekko/features/core/errors/app_exception.dart';

class MapsRemoteDatasource {
  final Dio dio;

  MapsRemoteDatasource({required this.dio});

  Future<void> createMapsDetails(CreateListMapDto createMap) async {
    try {
      final response = await dio.post(
        ApiConstants.createMapsDetails,
        data: createMap.toJson(),
        options: Options(
          headers: {'Authorization': 'Bearer ${createMap.maps[0].token}'},
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return;
      }
      throw const AppException(
        kind: AppErrorKind.service,
        userMessage: 'No pudimos guardar la ubicación.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos guardar la ubicación.',
      );
    }
  }

  Future<List<GetMapsDto>> getMapsDetails(String token) async {
    try {
      final response = await dio.get(
        ApiConstants.getMapsDetails,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      final body = response.data;
      if (body is Map && body['success'] == true) {
        final List<dynamic> dataList = body['data'] as List<dynamic>;

        return dataList
            .map(
              (data) => GetMapsDto(
                id: data['id'] as int,
                typeMap: data['typeMap'],
                latitud: (data['latitude'] as num).toDouble(),
                longitude: (data['longitude'] as num).toDouble(),
              ),
            )
            .toList();
      }
      throw const AppException(
        kind: AppErrorKind.service,
        userMessage: 'No pudimos obtener las ubicaciones guardadas.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos obtener las ubicaciones guardadas.',
      );
    }
  }

  Future<void> updateMapsDetails(UpdateMapDto updateMap) async {
    try {
      final response = await dio.put(
        ApiConstants.updateMapsDetails,
        data: updateMap.toJson(),
        options: Options(
          headers: {'Authorization': 'Bearer ${updateMap.token}'},
        ),
      );

      final body = response.data;
      if ((body is Map && body['success'] == true) ||
          response.statusCode == 200) {
        return;
      }
      throw const AppException(
        kind: AppErrorKind.service,
        userMessage: 'No pudimos actualizar la ubicación.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos actualizar la ubicación.',
      );
    }
  }
}
