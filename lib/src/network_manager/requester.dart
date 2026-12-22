import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:hubtel_merchant_checkout_sdk/src/network_manager/network_manager.dart';
import '../resources/network_manager_strings.dart';

class Response {
  ApiResult? apiResult;
  dynamic response;
  String? rawResponse;

  Response({this.apiResult, this.response, this.rawResponse});
}

class Requester {
  // AppPrefManager manager;

  Requester();

  late http.Response _response;

  Future<Response> makeRequest({
    required Future<ApiEndPoint> apiEndPoint,
  }) async {
    final endPoint = await apiEndPoint;

    var headers = endPoint.headers;

    var timeOutDuration = const Duration(seconds: 60);

    try {
      _response = await runRequest(endPoint, headers).timeout(timeOutDuration);
    } catch (e) {
      log(e.toString());
      return formatErrorMessage(e, e.toString());
    }

    try {
      // Never log headers or bodies: they carry the API key and card details.
      log(
        '${endPoint.requestType.name} ${endPoint.path}: ${_response.statusCode}',
        name: 'HubtelCheckout',
      );

      var jsonResponse = json.decode(_response.body);

      if (_response.statusCode >= 200 && _response.statusCode < 300) {
        return Response(
          apiResult: ApiResult.Success,
          response: jsonResponse,
          rawResponse: _response.body,
        );
      } else {
        return Response(apiResult: ApiResult.Error, response: jsonResponse);
      }
    } catch (e) {
      log(e.toString());
      return formatErrorMessage(e, NetworkStrings.somethingWentWrong);
    }
  }

  Future<http.Response> runRequest(
    ApiEndPoint request,
    Map<String, String> headers,
  ) {
    switch (request.requestType) {
      case HttpVerb.GET:
        return http.get(request.address, headers: headers);
      case HttpVerb.DELETE:
        return http.delete(request.address, headers: headers);
      case HttpVerb.PATCH:
        return http.patch(
          request.address,
          headers: headers,
          body: request.body.toJson(),
        );
      case HttpVerb.PUT:
        return http.put(
          request.address,
          headers: headers,
          body: request.body.toJson(),
        );
      default:
        return http.post(
          request.address,
          headers: headers,
          body: request.body.toJson(),
        );
    }
  }

  Response formatErrorMessage(Object error, String defaultErrorMessage) {
    final (apiResult, message) = switch (error) {
      HandshakeException() => (ApiResult.Error, NetworkStrings.handShakeError),
      CertificateException() => (
        ApiResult.Error,
        NetworkStrings.certificateError,
      ),
      TlsException() => (
        ApiResult.Error,
        'SSL error occurred ${error.message}',
      ),
      FormatException() => (ApiResult.Error, NetworkStrings.formatError),
      TimeoutException() => (
        ApiResult.NoInternet,
        NetworkStrings.connectionTimeOut,
      ),
      // http reports lost connections as ClientException.
      IOException() || http.ClientException() => (
        ApiResult.NoInternet,
        NetworkStrings.internetError,
      ),
      _ => (ApiResult.Error, defaultErrorMessage),
    };

    return Response(apiResult: apiResult, response: {'message': message});
  }
}
