import 'package:dio/dio.dart';
import 'package:tekko/features/api/data/models/donation.dart';
import 'package:tekko/features/core/constants/api_constants.dart';
import 'package:tekko/features/core/errors/app_error_mapper.dart';

class DonationRemoteDatasource {
  final Dio dio;

  DonationRemoteDatasource({required this.dio});

  Future<String> createPaymentIntent(Donation donation) async {
    try {
      final response = await dio.post(
        ApiConstants.stripePaymentIntent,
        data: {
          'amount': donation.amount,
          'currency': donation.currency,
          'fullName': donation.fullName,
          'email': donation.email,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer ${donation.token}',
          },
        ),
      );

      final data = response.data;
      final secret = data is Map ? data['clientSecret'] : null;
      if (secret is! String || secret.isEmpty) {
        throw AppErrorMapper.fromError(
          const FormatException('Invalid payment intent response'),
          fallbackMessage: 'No pudimos preparar el pago en este momento.',
        );
      }
      return secret;
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos preparar el pago en este momento.',
      );
    }
  }
}
