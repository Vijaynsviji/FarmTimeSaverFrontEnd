

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class Buttons extends StatelessWidget{
  final String Name;
  final Color buttonColor;
  final Color textColor;
  void Function()? onPressed;

  Buttons({required this.Name,required this.buttonColor,required this.textColor,required this.onPressed});

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return ElevatedButton(onPressed: onPressed,style: ElevatedButton.styleFrom(
      elevation: 0,backgroundColor: buttonColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(5.0),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 35,vertical: 20)
    ), child: Text(Name,style: TextStyle(color: textColor,fontFamily: "Open_Sans",fontWeight: FontWeight.w600),),
    );
  }
}