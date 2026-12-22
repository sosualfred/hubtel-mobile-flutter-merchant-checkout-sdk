import 'package:material_ui/material_ui.dart';
import 'package:hubtel_merchant_checkout_sdk/src/custom_components/custom_components.dart';
import 'package:hubtel_merchant_checkout_sdk/src/utils/utils.dart';

import '../core_ui/core_ui.dart';
import '../platform/models/models.dart';
import '../resources/resources.dart';

class PaymentInfoCard extends StatelessWidget {
  final PurchaseInfo checkoutPurchase;
  final BusinessInfo businessInfo;
  final double? checkoutFees;
  final double? totalAmountPayable;

  const PaymentInfoCard({
    super.key,
    required this.checkoutPurchase,
    required this.businessInfo,
    this.checkoutFees,
    this.totalAmountPayable,
  });

  // final CheckoutPurchase checkoutPurchase;
  // final List<CheckoutFee> checkoutFees;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.maxFinite,
      margin: const EdgeInsets.symmetric(
        horizontal: Dimens.paddingDefault,
        // vertical: AppDimens.paddingDefaultNormal,
      ),
      // decoration: BoxDecoration(border: Border.all(color: Colors.blue)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          RotatedBox(
            quarterTurns: 2,
            child: ClipPath(
              clipper: ZigzagClipper(lineCount: 34, lineHeight: 5),
              child: Container(
                height: 30,
                width: double.maxFinite,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: HubtelColors.neutral.shade100,
                  border: Border.symmetric(
                    vertical: BorderSide(color: HubtelColors.neutral.shade400),
                  ),
                ),
              ),
            ),
          ),

          //
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Dimens.paddingDefault,
            ),
            decoration: BoxDecoration(
              color: HubtelColors.neutral.shade100,
              border: Border(
                left: BorderSide(color: HubtelColors.neutral.shade400),
                right: BorderSide(color: HubtelColors.neutral.shade400),
                bottom: BorderSide(color: HubtelColors.neutral.shade400),
              ),
            ),
            child: Column(
              children: [
                //
                const SizedBox(height: Dimens.paddingNano),

                Row(
                  // business info
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    AppImageWidget(
                      //logo
                      imageUrl: businessInfo.businessImageUrl,
                      borderRadius: Dimens.normalCircleAvatarRadius,
                      height: 48,
                      width: 48,
                    ),
                    const SizedBox(width: Dimens.normalSpacing),
                    Flexible(
                      child: Column(
                        //name
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            businessInfo.businessName,
                            style: AppTextStyle.body2().copyWith(
                              color: HubtelColors.neutral.shade900,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                          //
                          const SizedBox(height: Dimens.paddingMicro),
                        ],
                      ),
                    ),
                  ],
                ),

                //
                const SizedBox(height: Dimens.paddingNano),

                //
                Divider(
                  color: HubtelColors.neutral.shade400,
                  thickness: 1,
                  // height: 0,
                ),

                //
                const SizedBox(height: Dimens.paddingDefault),

                PaymentCardHorizontalInfo(
                  detail: CheckoutStrings.amount,
                  value: checkoutPurchase.amount,
                ),

                const SizedBox(height: Dimens.paddingNano),

                PaymentCardHorizontalInfo(
                  detail: CheckoutStrings.fees,
                  value: checkoutFees,
                ),

                const SizedBox(height: Dimens.paddingDefault),
              ],
            ),
          ),

          ClipPath(
            clipper: ZigzagClipper(lineCount: 34, lineHeight: 10),
            child: Container(
              width: double.maxFinite,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                // color: HubtelColors.yellow.shade200,
                color: ThemeConfig.themeColor.withValues(alpha: 0.3),
                border: Border(
                  left: BorderSide(color: HubtelColors.neutral.shade400),
                  right: BorderSide(color: HubtelColors.neutral.shade400),
                  top: BorderSide(color: HubtelColors.neutral.shade400),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: Dimens.paddingDefault),
                  //
                  Text(
                    CheckoutStrings.youWillBeCharged,
                    style: AppTextStyle.caption().copyWith(
                      // color: Theme.of(context).primaryColor.withValues(alpha: 1),
                    ),
                  ),

                  const SizedBox(height: Dimens.paddingNano),

                  Text(
                    (totalAmountPayable ?? checkoutPurchase.amount)
                        .formatMoney(),
                    style: AppTextStyle.headline2().copyWith(
                      color: HubtelColors.neutral.shade900,
                    ),
                  ),

                  const SizedBox(height: Dimens.mediumSpacing),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
