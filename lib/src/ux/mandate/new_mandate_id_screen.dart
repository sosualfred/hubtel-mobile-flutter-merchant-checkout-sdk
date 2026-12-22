import 'package:material_ui/material_ui.dart';
import '/src/extensions/widget_extensions.dart';
import '/src/network_manager/network_manager.dart';
import '/src/platform/models/models.dart';
import '/src/ux/home/check_status_screen.dart';
import '/src/core_ui/core_ui.dart';
import '/src/ux/view_model/checkout_view_model.dart';
import '/src/resources/checkout_strings.dart';

class NewMandateIdScreen extends StatefulWidget {
  const NewMandateIdScreen({required this.momoRequest, super.key});

  final MobileMoneyPaymentRequest momoRequest;

  @override
  State<NewMandateIdScreen> createState() => _NewMandateIdScreenState();
}

class _NewMandateIdScreenState extends State<NewMandateIdScreen> {
  final state = NewMandateIdScreenState();

  final _mandateIdController = TextEditingController();

  final viewModel = CheckoutViewModel();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppPage(
        title: 'Mandate ID',
        bottomNavigation: Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16),
          child: ValueListenableBuilder(
            valueListenable: state,
            builder: (context, value, child) {
              return CustomButton(
                title: 'Continue'.toUpperCase(),
                isEnabled: state.validated,
                buttonAction: () => {_makeCheckoutPayment()},
                isDisabledBgColor: HubtelColors.lighterGrey,
                disabledTitleColor: HubtelColors.grey,
                style: HubtelButtonStyle.solid,
                isEnabledBgColor: ThemeConfig.themeColor,
              );
            },
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(Dimens.paddingDefault),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: Dimens.paddingDefault),
                  Text(
                    'Mandate ID',
                    style: AppTextStyle.body1(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: Dimens.paddingDefault),
                  InputField(
                    controller: _mandateIdController,
                    hintText: CheckoutStrings.mandateIdHint,
                    onChanged: (value) {
                      state.onIdChanged(value);
                      // log('$runtimeType ${state.mobileNumber.value}');
                    },
                    inputType: TextInputType.number,
                    // autofocus: true,
                    hasFill: true,
                    focusBorderColor: Colors.transparent,
                  ),
                  const SizedBox(height: Dimens.paddingDefault),
                  Text(
                    CheckoutStrings.gMoneyInstructionsHeading,
                    style: AppTextStyle.body2().copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: Dimens.paddingDefault),
                  Text(
                    CheckoutStrings.gMoneySteps,
                    style: AppTextStyle.body2(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _makeCheckoutPayment() async {
    widget.showLoadingDialog(context: context, text: "Please Wait");

    widget.momoRequest.mandateId = state.value.id;

    viewModel.prefManager.mandateId = state.value.id;

    final response = await viewModel.payWithMomo(req: widget.momoRequest);

    if (!mounted) return;

    Navigator.pop(context);

    if (response.state == UiState.success) {
      final data = response.data;

      Navigator.push(
        context,
        CheckoutPageRoute(
          builder: (context) =>
              CheckStatusScreen(checkoutResponse: data ?? MomoResponse()),
        ),
      );
    } else {
      widget.showErrorDialog(
        context: context,
        message: response.message,
        onOkayTap: () {
          Navigator.pop(context);
        },
      );
    }
  }
}

class NewMandateIdScreenState extends ValueNotifier<MandateScreenUiModel> {
  NewMandateIdScreenState() : super(MandateScreenUiModel());

  // CheckoutViewModel checkoutViewModel;

  bool get validated => value.isButtonEnabled;

  void onIdChanged(String id) {
    value.id = id;
    value.isButtonEnabled = value.id.length >= 5;
    notifyListeners();
  }

  void submit() {}
}

class MandateScreenUiModel {
  bool isButtonEnabled = false;
  String id = '';
}
