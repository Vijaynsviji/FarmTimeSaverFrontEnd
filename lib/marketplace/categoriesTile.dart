


import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class CategoriesTiles extends StatelessWidget{
  final String Name;
  final bool isActive;


  CategoriesTiles({
    super.key,
    required this.Name,
    required this.isActive,
});


  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 15),
      decoration: BoxDecoration(
        color:  isActive?const Color(0XFF1d1d1d):Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(Name,style: TextStyle(fontWeight: FontWeight.w700,fontFamily: 'Open_sans',
          color: !isActive?Colors.grey[600]:Colors.white),),
    );
  }

}