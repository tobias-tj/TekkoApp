import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tekko/features/api/data/models/get_book_dto.dart';
import 'package:tekko/features/api/data/models/get_book_kid_dto.dart';
import 'package:tekko/features/core/constants/api_constants.dart';
import 'package:tekko/features/core/errors/app_error_mapper.dart';
import 'package:tekko/features/core/errors/app_exception.dart';

class BooksRemoteDatasource {
  final Dio dio;

  BooksRemoteDatasource({required this.dio});

  Future<GetBookDto> getBooksInfo({
    required String token,
    required int level,
    required int limit,
    required int page,
  }) async {
    try {
      final response = await dio.get(
        ApiConstants.getBooksInfoEndpoint,
        queryParameters: {
          'level': level,
          'page': page,
          'limit': limit,
        },
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      final body = response.data;
      if (body is Map && body['success'] == true) {
        final List<dynamic> list = body['data'] as List<dynamic>;
        final pagination = body['pagination'] as Map<String, dynamic>;

        final books = list.map((book) {
          return Books(
            libroId: book['libroId'],
            nivelId: book['nivelId'],
            titulo: book['titulo'],
            descripcion: book['descripcion'],
            totalPaginas: book['totalPaginas'],
            portada: book['portada'],
            isVisible: book['isVisible'],
          );
        }).toList();

        return GetBookDto(
          booksListData: books,
          hasMore: pagination['hasMore'] == true,
        );
      }

      throw const AppException(
        kind: AppErrorKind.service,
        userMessage: 'No pudimos cargar la lista de libros.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos cargar la lista de libros.',
      );
    }
  }

  Future<File> getBookPdf({
    required String token,
    required int bookId,
  }) async {
    try {
      final response = await dio.get<List<int>>(
        '/books/$bookId/pdf',
        options: Options(
          responseType: ResponseType.bytes,
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        throw const AppException(
          kind: AppErrorKind.notFound,
          userMessage: 'Este cuento no está disponible en este momento.',
        );
      }

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/book_$bookId.pdf');
      await file.writeAsBytes(bytes);
      return file;
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos abrir el cuento. Intenta nuevamente.',
      );
    }
  }

  Future<bool> createBlockBook({
    required String token,
    required int bookId,
  }) async {
    try {
      final response = await dio.post(
        ApiConstants.blockBookEndpoint,
        data: {'bookId': bookId},
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return true;
      }
      throw const AppException(
        kind: AppErrorKind.service,
        userMessage: 'No pudimos ocultar el libro.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos ocultar el libro. Intenta de nuevo.',
      );
    }
  }

  Future<bool> deleteBlockBook({
    required String token,
    required int bookId,
  }) async {
    try {
      final response = await dio.post(
        ApiConstants.deleteBlockEndpoint,
        data: {'bookId': bookId},
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      }
      throw const AppException(
        kind: AppErrorKind.service,
        userMessage: 'No pudimos volver a mostrar el libro.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos mostrar el libro. Intenta de nuevo.',
      );
    }
  }

  Future<GetBookKidDto> getKidBooks({
    required String token,
    required int level,
    required int limit,
    required int page,
  }) async {
    try {
      final response = await dio.get(
        ApiConstants.getKidBooksEndpoint,
        queryParameters: {
          'level': level,
          'page': page,
          'limit': limit,
        },
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      final body = response.data;
      if (body is Map && body['success'] == true) {
        final List<dynamic> list = body['data'] as List<dynamic>;
        final pagination = body['pagination'] as Map<String, dynamic>;

        final books = list.map((book) {
          return BooksKid(
            libroId: book['libroId'],
            nivelId: book['nivelId'],
            titulo: book['titulo'],
            descripcion: book['descripcion'],
            totalPaginas: book['totalPaginas'],
            portada: book['portada'],
          );
        }).toList();

        return GetBookKidDto(
          booksListData: books,
          hasMore: pagination['hasMore'] == true,
        );
      }

      throw const AppException(
        kind: AppErrorKind.service,
        userMessage: 'No pudimos cargar los cuentos.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos cargar los cuentos.',
      );
    }
  }
}
