import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ShowAlert extends StatelessWidget{
  final String title;
  final String content;
  final bool isWarning;
  void Function()? onPressed;

  ShowAlert({
    required this.title,
    required this.content,
    this.isWarning = true,
    this.onPressed,
});


  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        if(isWarning==false) TextButton(onPressed: onPressed, child: const Text("Yes")),
        TextButton(onPressed: (){
          Navigator.of(context).pop();
        }, child: const Text("Cancel"))
      ],
    );
  }

}