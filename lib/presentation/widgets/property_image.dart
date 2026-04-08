import 'package:flutter/material.dart';

class PropertyImage extends StatelessWidget {
  final String propertyType;
  final double? height;
  final double? width;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const PropertyImage({
    Key? key,
    required this.propertyType,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius,
  }) : super(key: key);

  String _getPropertyImage() {
    switch (propertyType) {
      case 'apartment':
        return 'assets/images/apartment.jpg';
      case 'house':
        return 'assets/images/house.jpg';
      case 'villa':
        return 'assets/images/villa.jpg';
      case 'commercial':
        return 'assets/images/commercial.jpg';
      default:
        return 'assets/images/apartment.jpg';
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget imageWidget = Image.asset(
      _getPropertyImage(),
      height: height,
      width: width,
      fit: fit,
    );

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: imageWidget);
    }

    return imageWidget;
  }
}
