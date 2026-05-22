import 'package:flutter/widgets.dart';

class Dimensions {

  // Internal helpers to read MediaQuery size
  static double height(BuildContext c) => MediaQuery.of(c).size.height;
  static double width(BuildContext c) => MediaQuery.of(c).size.width;


  // Page view sizes
  static double pageView(BuildContext c) => height(c) / 2.64;
  static double pageViewContainer(BuildContext c) => height(c) / 3.84;
  static double pageViewTextContainer(BuildContext c) => height(c) / 7.03;

  // Spacing
  static double height10(BuildContext c) => height(c) / 84.4;
  static double height20(BuildContext c) => height(c) / 42.2;
  static double height15(BuildContext c) => height(c) / 56.27;
  static double height30(BuildContext c) => height(c) / 28.13;
  static double height45(BuildContext c) => height(c) / 18.76;


  static double width10(BuildContext c) => width(c) / 84.4;
  static double width20(BuildContext c) => width(c) / 42.2;
  static double width15(BuildContext c) => width(c) / 56.27;
  static double width30(BuildContext c) => width(c) / 28.13;
  static double width45(BuildContext c) => width(c) / 18.76;


  // Fonts & radius
  static double font16(BuildContext c) => height(c) / 52.75;
  static double font20(BuildContext c) => height(c) / 42.2;
  static double font26(BuildContext c) => height(c) / 32.46;
  static double radius20(BuildContext c) => height(c) / 42.2;
  static double radius30(BuildContext c) => height(c) / 28.13;
  static double radius15(BuildContext c) => height(c) / 56.27;

  static double iconSize24(BuildContext c) => height(c) / 35.17;
  static double iconSize16(BuildContext c) => height(c) / 52.75;

  //list view sizes
  static double listViewImgSize(BuildContext c) => width(c) / 3.25;
  static double listViewTextContSize(BuildContext c) => width(c) / 3.9;

  static double PopularFoodImgSize(BuildContext c) => height(c) / 2.41;

  static double bottomHeighBar(BuildContext c) => height(c) / 7.03;

  static double splashImg(BuildContext c) => height(c) / 3.38;

  static double screenHeight(BuildContext c) => height(c);

  static double screenWidth(BuildContext c) => width(c);
}
