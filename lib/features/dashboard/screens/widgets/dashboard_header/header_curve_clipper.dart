import 'package:flutter/material.dart';

import 'header_curve_path.dart';

class HeaderCurveClipper extends CustomClipper<Path> {
  const HeaderCurveClipper();

  @override
  Path getClip(Size size) => buildHeaderFillPath(size);

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
