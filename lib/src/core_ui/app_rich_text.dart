import 'package:flutter/widgets.dart';

import 'core_ui.dart';

class AppRichText extends StatelessWidget {
  const AppRichText({
    super.key,
    required this.text,
    this.otherTexts,
    this.height,
    this.maxLines,
    this.color,
    this.fontWeight,
    this.textOverflow = TextOverflow.ellipsis,
    this.fontSize,
    this.textAlign = TextAlign.start,
    this.textScaleFactor,
  });

  final String text;
  final double? height;
  final double? textScaleFactor;
  final List<InlineSpan>? otherTexts;
  final int? maxLines;
  final TextOverflow textOverflow;
  final Color? color;
  final FontWeight? fontWeight;
  final double? fontSize;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    return RichText(
      maxLines: maxLines,
      overflow: textOverflow,
      textAlign: textAlign,
      text: TextSpan(
        text: text,
        style: AppTextStyle.body1().copyWith(
          fontSize: fontSize ?? Dimens.body1,
          height: height,
          color: color ?? HubtelColors.neutral.shade900,
          fontWeight: fontWeight,
          // fontFamily: AppTheme.appFontFamilyName,
        ),
        children: otherTexts,
      ),
      textScaler: TextScaler.linear(textScaleFactor ?? 1.0),
    );
  }
}
