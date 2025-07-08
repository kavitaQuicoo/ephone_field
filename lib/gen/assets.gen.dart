/// GENERATED CODE - DO NOT MODIFY BY HAND
/// *****************************************************
///  FlutterGen
/// *****************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: directives_ordering,unnecessary_import,implicit_dynamic_list_literal,deprecated_member_use

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart' as _svg;
import 'package:vector_graphics/vector_graphics.dart' as _vg;

class $AssetsImagesGen {
  const $AssetsImagesGen();

  /// File path: assets/images/applelogo.png
  AssetGenImage get applelogo =>
      const AssetGenImage('assets/images/applelogo.png');

  /// File path: assets/images/banner1.png
  AssetGenImage get banner1 => const AssetGenImage('assets/images/banner1.png');

  /// File path: assets/images/car_icon.png
  AssetGenImage get carIcon =>
      const AssetGenImage('assets/images/car_icon.png');

  /// File path: assets/images/car_icon2.png
  AssetGenImage get carIcon2 =>
      const AssetGenImage('assets/images/car_icon2.png');

  /// File path: assets/images/coin-holding 1.png
  AssetGenImage get coinHolding1 =>
      const AssetGenImage('assets/images/coin-holding 1.png');

  /// File path: assets/images/driver_acc.png
  AssetGenImage get driverAcc =>
      const AssetGenImage('assets/images/driver_acc.png');

  /// File path: assets/images/driver_license.png
  AssetGenImage get driverLicense =>
      const AssetGenImage('assets/images/driver_license.png');

  /// File path: assets/images/gmail.png
  AssetGenImage get gmail => const AssetGenImage('assets/images/gmail.png');

  /// File path: assets/images/location_icon.png
  AssetGenImage get locationIcon =>
      const AssetGenImage('assets/images/location_icon.png');

  /// File path: assets/images/money-wallet 1.png
  AssetGenImage get moneyWallet1 =>
      const AssetGenImage('assets/images/money-wallet 1.png');

  /// File path: assets/images/offline_mode_logo.png
  AssetGenImage get offlineModeLogo =>
      const AssetGenImage('assets/images/offline_mode_logo.png');

  /// File path: assets/images/police-check.png
  AssetGenImage get policeCheck =>
      const AssetGenImage('assets/images/police-check.png');

  /// File path: assets/images/proofIdentity.png
  AssetGenImage get proofIdentity =>
      const AssetGenImage('assets/images/proofIdentity.png');

  /// File path: assets/images/sedan-left angle.png
  AssetGenImage get sedanLeftAngle =>
      const AssetGenImage('assets/images/sedan-left angle.png');

  /// File path: assets/images/user_profile.png
  AssetGenImage get userProfile =>
      const AssetGenImage('assets/images/user_profile.png');

  /// File path: assets/images/vevo.png
  AssetGenImage get vevo => const AssetGenImage('assets/images/vevo.png');

  /// List of all assets
  List<AssetGenImage> get values => [
    applelogo,
    banner1,
    carIcon,
    carIcon2,
    coinHolding1,
    driverAcc,
    driverLicense,
    gmail,
    locationIcon,
    moneyWallet1,
    offlineModeLogo,
    policeCheck,
    proofIdentity,
    sedanLeftAngle,
    userProfile,
    vevo,
  ];
}

class $AssetsSvgGen {
  const $AssetsSvgGen();

  /// File path: assets/svg/BG.svg
  SvgGenImage get bg => const SvgGenImage('assets/svg/BG.svg');

  /// File path: assets/svg/badge.svg
  SvgGenImage get badge => const SvgGenImage('assets/svg/badge.svg');

  /// File path: assets/svg/calender.svg
  SvgGenImage get calender => const SvgGenImage('assets/svg/calender.svg');

  /// File path: assets/svg/document 1.svg
  SvgGenImage get document1 => const SvgGenImage('assets/svg/document 1.svg');

  /// File path: assets/svg/driver_license.svg
  SvgGenImage get driverLicense =>
      const SvgGenImage('assets/svg/driver_license.svg');

  /// File path: assets/svg/location.svg
  SvgGenImage get location => const SvgGenImage('assets/svg/location.svg');

  /// File path: assets/svg/notification_icon.svg
  SvgGenImage get notificationIcon =>
      const SvgGenImage('assets/svg/notification_icon.svg');

  /// File path: assets/svg/oneappdoesitall.svg
  SvgGenImage get oneappdoesitall =>
      const SvgGenImage('assets/svg/oneappdoesitall.svg');

  /// File path: assets/svg/receipt.svg
  SvgGenImage get receipt => const SvgGenImage('assets/svg/receipt.svg');

  /// File path: assets/svg/time.svg
  SvgGenImage get time => const SvgGenImage('assets/svg/time.svg');

  /// File path: assets/svg/upload_file.svg
  SvgGenImage get uploadFile => const SvgGenImage('assets/svg/upload_file.svg');

  /// List of all assets
  List<SvgGenImage> get values => [
    bg,
    badge,
    calender,
    document1,
    driverLicense,
    location,
    notificationIcon,
    oneappdoesitall,
    receipt,
    time,
    uploadFile,
  ];
}

class Assets {
  const Assets._();

  static const $AssetsImagesGen images = $AssetsImagesGen();
  static const $AssetsSvgGen svg = $AssetsSvgGen();
}

class AssetGenImage {
  const AssetGenImage(this._assetName, {this.size, this.flavors = const {}});

  final String _assetName;

  final Size? size;
  final Set<String> flavors;

  Image image({
    Key? key,
    AssetBundle? bundle,
    ImageFrameBuilder? frameBuilder,
    ImageErrorWidgetBuilder? errorBuilder,
    String? semanticLabel,
    bool excludeFromSemantics = false,
    double? scale,
    double? width,
    double? height,
    Color? color,
    Animation<double>? opacity,
    BlendMode? colorBlendMode,
    BoxFit? fit,
    AlignmentGeometry alignment = Alignment.center,
    ImageRepeat repeat = ImageRepeat.noRepeat,
    Rect? centerSlice,
    bool matchTextDirection = false,
    bool gaplessPlayback = true,
    bool isAntiAlias = false,
    String? package,
    FilterQuality filterQuality = FilterQuality.medium,
    int? cacheWidth,
    int? cacheHeight,
  }) {
    return Image.asset(
      _assetName,
      key: key,
      bundle: bundle,
      frameBuilder: frameBuilder,
      errorBuilder: errorBuilder,
      semanticLabel: semanticLabel,
      excludeFromSemantics: excludeFromSemantics,
      scale: scale,
      width: width,
      height: height,
      color: color,
      opacity: opacity,
      colorBlendMode: colorBlendMode,
      fit: fit,
      alignment: alignment,
      repeat: repeat,
      centerSlice: centerSlice,
      matchTextDirection: matchTextDirection,
      gaplessPlayback: gaplessPlayback,
      isAntiAlias: isAntiAlias,
      package: package,
      filterQuality: filterQuality,
      cacheWidth: cacheWidth,
      cacheHeight: cacheHeight,
    );
  }

  ImageProvider provider({AssetBundle? bundle, String? package}) {
    return AssetImage(_assetName, bundle: bundle, package: package);
  }

  String get path => _assetName;

  String get keyName => _assetName;
}

class SvgGenImage {
  const SvgGenImage(this._assetName, {this.size, this.flavors = const {}})
    : _isVecFormat = false;

  const SvgGenImage.vec(this._assetName, {this.size, this.flavors = const {}})
    : _isVecFormat = true;

  final String _assetName;
  final Size? size;
  final Set<String> flavors;
  final bool _isVecFormat;

  _svg.SvgPicture svg({
    Key? key,
    bool matchTextDirection = false,
    AssetBundle? bundle,
    String? package,
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    AlignmentGeometry alignment = Alignment.center,
    bool allowDrawingOutsideViewBox = false,
    WidgetBuilder? placeholderBuilder,
    String? semanticsLabel,
    bool excludeFromSemantics = false,
    _svg.SvgTheme? theme,
    ColorFilter? colorFilter,
    Clip clipBehavior = Clip.hardEdge,
    @deprecated Color? color,
    @deprecated BlendMode colorBlendMode = BlendMode.srcIn,
    @deprecated bool cacheColorFilter = false,
  }) {
    final _svg.BytesLoader loader;
    if (_isVecFormat) {
      loader = _vg.AssetBytesLoader(
        _assetName,
        assetBundle: bundle,
        packageName: package,
      );
    } else {
      loader = _svg.SvgAssetLoader(
        _assetName,
        assetBundle: bundle,
        packageName: package,
        theme: theme,
      );
    }
    return _svg.SvgPicture(
      loader,
      key: key,
      matchTextDirection: matchTextDirection,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      allowDrawingOutsideViewBox: allowDrawingOutsideViewBox,
      placeholderBuilder: placeholderBuilder,
      semanticsLabel: semanticsLabel,
      excludeFromSemantics: excludeFromSemantics,
      colorFilter:
          colorFilter ??
          (color == null ? null : ColorFilter.mode(color, colorBlendMode)),
      clipBehavior: clipBehavior,
      cacheColorFilter: cacheColorFilter,
    );
  }

  String get path => _assetName;

  String get keyName => _assetName;
}
