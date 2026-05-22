import 'package:flutter/material.dart';
import 'package:flutter_application/utils/dimensions.dart';
import 'package:flutter_application/widgets/small_text.dart';

class IconAndTextWidget extends StatefulWidget {
  final IconData icon;
  final String text;
  final Color iconColor;
  const IconAndTextWidget({
    Key? key,
    required this.icon,
    required this.text,
    required this.iconColor,
  }) : super(key: key);

  @override
  State<IconAndTextWidget> createState() => _IconAndTextWidgetState();
}

class _IconAndTextWidgetState extends State<IconAndTextWidget> {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          widget.icon,
          color: widget.iconColor,
          size: Dimensions.iconSize24(context),
        ),
        SizedBox(width: 5),
        SmallText(text: widget.text),
      ],
    );
  }
}
