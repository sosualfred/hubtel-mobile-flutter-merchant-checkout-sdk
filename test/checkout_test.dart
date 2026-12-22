import 'dart:async';
import 'dart:convert';
import 'dart:io';

// Apps that have not migrated to material_ui must still be able to host the SDK.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:hubtel_merchant_checkout_sdk/hubtel_merchant_checkout_sdk.dart';
import 'package:hubtel_merchant_checkout_sdk/src/network_manager/network_manager.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

final hosts = {
  'legacy Material': (
    app: (Widget home) => legacy.MaterialApp(home: home) as Widget,
    route: (WidgetBuilder b) =>
        legacy.MaterialPageRoute<Object?>(builder: b) as Route<Object?>,
  ),
  'material_ui': (
    app: (Widget home) => MaterialApp(home: home) as Widget,
    route: (WidgetBuilder b) =>
        MaterialPageRoute<Object?>(builder: b) as Route<Object?>,
  ),
};

/// Replies to each request with the entry for the last segment of its path. An
/// [http.Response] is sent as is; anything else becomes the `data` of a 200.
class FakeApi {
  FakeApi(this.replies);

  final Map<String, Object> replies;
  final requests = <http.Request>[];

  /// The value of [field] in each request made to [endpoint].
  List<Object?> sent(String endpoint, String field) => [
    for (final request in requests)
      if (request.url.pathSegments.last == endpoint)
        (jsonDecode(request.body) as Map)[field],
  ];

  late final client = MockClient((request) async {
    requests.add(request);
    final reply = replies[request.url.pathSegments.last]!;
    if (reply is Exception) throw reply;
    return reply is http.Response
        ? reply
        : http.Response(jsonEncode({'data': reply}), 200);
  });
}

/// Opens the checkout from a host app and returns the result it pops with.
Future<Future<Object?>> openCheckout(
  WidgetTester tester,
  String host, {
  List<BankCardData>? savedCards,
}) async {
  // A 360dp wide phone, tall enough to need no scrolling.
  tester.view.physicalSize = const Size(1080, 3600);
  addTearDown(tester.view.reset);

  late BuildContext context;
  await tester.pumpWidget(
    hosts[host]!.app(
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    ),
  );
  final result = Navigator.push(
    context,
    hosts[host]!.route(
      (_) => CheckoutScreen(
        purchaseInfo: PurchaseInfo(
          amount: 10,
          customerPhoneNumber: '0541234567',
          purchaseDescription: 'Camera',
          clientReference: 'ref-1',
        ),
        configuration: HubtelCheckoutConfiguration(
          merchantID: '1',
          callbackUrl: 'https://example.com',
          merchantApiKey: 'key',
        ),
        savedBankCards: savedCards,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return result;
}

Future<void> tap(WidgetTester tester, Object target) async {
  await tester.tap(target is Finder ? target : find.text(target as String));
  await tester.pumpAndSettle();
}

const fees = {
  'fees': 0.5,
  'amountPayable': 10.5,
  'checkoutType': 'receivemoneyprompt',
};

void main() {
  // Real glyph widths, so that overflows on a small phone are reported.
  setUpAll(() async {
    for (final family in ['NunitoSans', 'Roboto']) {
      final font = FontLoader(family);
      for (final file in ['regular', 'extrabold']) {
        final bytes = File('assets/fonts/nunitosans_$file.ttf').readAsBytes();
        font.addFont(bytes.then(ByteData.sublistView));
      }
      await font.load();
    }
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    WebViewPlatform.instance = FakeWebViewPlatform();
  });

  for (final host in hosts.keys) {
    group('in a $host app', () {
      testWidgets('pays with mobile money', (tester) async {
        final api = FakeApi({
          'checkoutchannels': {
            'channels': ['mtn-gh'],
            'businessName': 'Shop',
          },
          'feecalculation': fees,
          'prompt': {'transactionId': 'tx-1', 'clientReference': 'ref-1'},
          'statuscheck': {'status': 'Paid'},
        });
        await http.runWithClient(() async {
          final result = await openCheckout(tester, host);
          expect(find.text('Shop'), findsOneWidget);

          await tap(tester, 'Mobile Money');
          await tester.enterText(find.byType(TextField).first, '0541234567');
          await tester.pumpAndSettle();
          await tap(tester, 'PAY GHS 10.50');
          await tap(tester, 'Okay');
          await tap(tester, 'I HAVE PAID');
          await tap(tester, 'DONE');

          final status = await result as CheckoutCompletionStatus;
          expect(status.status, UnifiedCheckoutPaymentStatus.paymentSuccess);
          expect(status.transactionId, 'tx-1');
        }, () => api.client);
      });

      testWidgets('going back from the OTP cancels the checkout', (
        tester,
      ) async {
        final api = FakeApi({
          'checkoutchannels': {
            'channels': ['mtn-gh'],
            'requireMobileMoneyOTP': true,
          },
          'feecalculation': fees,
          'payment-otp': {'requestId': 'r', 'otpPrefix': 'ABCD'},
        });
        await http.runWithClient(() async {
          final result = await openCheckout(tester, host);
          await tap(tester, 'Mobile Money');
          await tester.enterText(find.byType(TextField).first, '0541234567');
          await tester.pumpAndSettle();
          await tap(tester, 'PAY GHS 10.50');
          await tap(tester, find.byIcon(Icons.chevron_left));

          final status = await result as CheckoutCompletionStatus;
          expect(
            status.status,
            UnifiedCheckoutPaymentStatus.userCancelledPayment,
          );
        }, () => api.client);
      });

      for (final saved in [false, true]) {
        final kind = saved ? 'saved' : 'new';
        testWidgets('a declined $kind card can be retried', (tester) async {
          const number = '4111111111111111';
          final api = FakeApi({
            'checkoutchannels': {
              'channels': ['cardnotpresent-visa'],
            },
            'feecalculation': fees,
            'initiate-authentication': {
              'transactionId': 'tx-1',
              'html': '<p></p>',
            },
            'tx-1': http.Response('{"message": "Card declined"}', 400),
          });
          await http.runWithClient(() async {
            await openCheckout(
              tester,
              host,
              savedCards: [
                if (saved)
                  BankCardData(
                    cardNumber: number,
                    cardExpiryDate: '12/30',
                    cvv: '123',
                  ),
              ],
            );
            await tap(tester, 'Bank Card');
            if (!saved) {
              for (final (i, text) in [number, '12/30', '123'].indexed) {
                await tester.enterText(find.byType(TextField).at(i), text);
              }
              await tester.pumpAndSettle();
            }

            for (var attempt = 1; attempt <= 2; attempt++) {
              await tester.tap(find.text('PAY GHS 10.50'));
              // The spinner keeps going until the web view reports back.
              await tester.pump();
              await tester.pump(const Duration(seconds: 1));
              FakeWebViewController.channels['DeviceCollectionComplete']!(
                const JavaScriptMessage(
                  message: 'CheckoutHtmlState.loadingBegan',
                ),
              );
              await tester.pumpAndSettle();
              expect(find.text('Card declined'), findsOneWidget);
              expect(
                api.sent('initiate-authentication', 'cardNumber'),
                List.filled(attempt, number),
              );
              await tester.tapAt(const Offset(5, 5));
              await tester.pumpAndSettle();
            }
          }, () => api.client);
        });
      }

      testWidgets('explains a lost connection', (tester) async {
        final api = FakeApi({
          'checkoutchannels': {
            'channels': ['mtn-gh', 'bankpay'],
          },
          'feecalculation': const SocketException('offline'),
        });
        await http.runWithClient(() async {
          await openCheckout(tester, host);
          await tap(tester, 'Cash / Cheque');
          expect(find.textContaining('internet connection'), findsOneWidget);
        }, () => api.client);
      });
    });
  }

  test('maps network errors', () {
    (ApiResult?, Object?) map(Object error) {
      final response = Requester().formatErrorMessage(error, 'fallback');
      return (response.apiResult, response.response['message']);
    }

    expect(map(http.ClientException('gone')).$1, ApiResult.NoInternet);
    expect(map(const SocketException('gone')).$1, ApiResult.NoInternet);
    expect(map(TimeoutException('slow')).$1, ApiResult.NoInternet);
    expect(map(const HandshakeException()).$1, ApiResult.Error);
    expect(map(StateError('bug')), (ApiResult.Error, 'fallback'));
  });
}

class FakeWebViewPlatform extends WebViewPlatform {
  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) => FakeWebViewController(params);

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) => FakeWebViewWidget(params);
}

class FakeWebViewController extends PlatformWebViewController {
  FakeWebViewController(super.params) : super.implementation();

  static final channels = <String, void Function(JavaScriptMessage)>{};

  @override
  Future<void> loadHtmlString(String html, {String? baseUrl}) async {}

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}

  @override
  Future<void> addJavaScriptChannel(JavaScriptChannelParams params) async {
    channels[params.name] = params.onMessageReceived;
  }
}

class FakeWebViewWidget extends PlatformWebViewWidget {
  FakeWebViewWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) => const SizedBox();
}
