import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class InkWellButton extends StatelessWidget{
  final String buttonName;
  final Color color;
  void Function()? onTap;
  final double radius;

  InkWellButton({
    super.key,
    required this.buttonName,
    required this.color,
    required this.onTap,
    this.radius = 7,
});




  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return InkWell(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(radius),
          ),
          child: Center(
              child: Text(
                buttonName,
                style: const TextStyle(
                    color: Colors.white,
                    fontFamily: "Open_Sans",
                    fontWeight: FontWeight.w600,
                    fontSize: 17),
              )),
        ),
      ),
    );
  }

}