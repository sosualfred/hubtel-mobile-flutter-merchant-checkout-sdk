import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import 'core_ui.dart';

class AppImageWidget extends StatelessWidget {
  final String? imageUrl;
  final File? file;
  final AssetImage? image;
  final double width;
  final double height;
  final double? borderRadius;
  final BoxFit? boxFit;

  const AppImageWidget({
    super.key,
    required this.imageUrl,
    this.borderRadius,
    this.width = Dimens.lgIconSize,
    this.height = Dimens.lgIconSize,
    this.boxFit,
  }) : file = null,
       image = null;

  const AppImageWidget.local({
    super.key,
    required this.image,
    this.width = Dimens.lgIconSize,
    this.height = Dimens.lgIconSize,
    this.borderRadius,
    this.boxFit,
  }) : imageUrl = null,
       file = null;

  const AppImageWidget.file({
    super.key,
    required this.file,
    this.width = Dimens.lgIconSize,
    this.height = Dimens.lgIconSize,
  }) : imageUrl = null,
       image = null,
       borderRadius = null,
       boxFit = BoxFit.cover;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: HubtelColors.neutral,
      width: width,
      height: height,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius ?? 8.0),
      child: switch ((image, file, imageUrl)) {
        (final image?, _, _) => Image(
          image: image,
          width: width,
          height: height,
          fit: boxFit,
          errorBuilder: (_, _, _) => placeholder,
        ),
        (_, final file?, _) => Image.file(
          file,
          width: width,
          height: height,
          fit: boxFit,
          errorBuilder: (_, _, _) => placeholder,
        ),
        (_, _, final url?) when url.isNotEmpty => CachedNetworkImage(
          imageUrl: url,
          width: width,
          height: height,
          fit: boxFit ?? BoxFit.cover,
          errorWidget: (_, _, _) => placeholder,
        ),
        _ => placeholder,
      },
    );
  }
}
