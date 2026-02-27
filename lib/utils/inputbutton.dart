

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class InputButton extends StatefulWidget{
  final String Name;
  final bool isPassField;
  final TextEditingController con;

  InputButton({
    required this.Name,
    required this.isPassField,
    required this.con,
});

  @override
  State<InputButton> createState() => _InputButtonState();
}

class _InputButtonState extends State<InputButton> {

  //toggle password variable
  bool _password = false;


  //setting the input text type as inputted type so that
  //for normal it shows the text and for password hides it.
  @override
  void initState(){
    _password = widget.isPassField;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return TextFormField(

      controller: widget.con,
      obscureText: _password,

      decoration: InputDecoration(

        //toggling the Eye Button.
        suffixIcon: widget.isPassField?IconButton(onPressed: (){
          setState(() {
            _password = !_password;
          });
        }, icon: _password?const Icon(Icons.visibility):const Icon(Icons.visibility_off)):null,
        filled: true,
        fillColor: const Color(0xFFf1f4ff),
        hintText: widget.Name,
        hintStyle: TextStyle(color: Colors.grey[700]),
        contentPadding: const EdgeInsets.only(left:20,top:20,bottom:25),

          //Border Styling when not Focused.
          enabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Colors.transparent), // No visible border
            borderRadius: BorderRadius.circular(12.0), // Border radius
          ),

        //Border Styling when Focused.
        focusedBorder: OutlineInputBorder(
            borderSide:
            const BorderSide(width: 2,color: Color(0xFF1F41BB)), //<-- SEE HERE
            borderRadius: BorderRadius.circular(10.0),
        )
      ),
    );
  }
}