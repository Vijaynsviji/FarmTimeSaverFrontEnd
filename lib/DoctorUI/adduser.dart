import 'package:farmtimesaver/http/loginauth.dart';
import 'package:farmtimesaver/utils/InkWellButton.dart';
import 'package:farmtimesaver/utils/alert.dart';
import 'package:farmtimesaver/utils/functions.dart';
import 'package:farmtimesaver/utils/inputbutton.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AddOfflineUser extends StatefulWidget {
  @override
  State<AddOfflineUser> createState() => _AddOfflineUserState();
}

class _AddOfflineUserState extends State<AddOfflineUser> {

  //text controller for the input fields.
  TextEditingController userName = TextEditingController();
  TextEditingController phoneNumber = TextEditingController();

  //drop down button variables
  String selectedValue = "English";
  List<DropdownMenuItem<String>> get dropdownItems {
    List<DropdownMenuItem<String>> menuItems = [
      DropdownMenuItem(
          value: 'English',
          child: Center(
              child: Text(
            'English',
            style:
                TextStyle(color: Colors.grey.shade700, fontFamily: 'open_sans'),
          ))),
      DropdownMenuItem(
          value: "Kannada",
          child: Center(
              child: Text("Kannada",
                  style: TextStyle(
                      color: Colors.grey.shade700, fontFamily: 'open_sans')))),
      DropdownMenuItem(
          value: "Hindi",
          child: Center(
              child: Text(
            "Hindi",
            style:
                TextStyle(color: Colors.grey.shade700, fontFamily: 'open_sans'),
          ))),
      DropdownMenuItem(
          value: "Telugu",
          child: Center(
              child: Text(
            "Telugu",
            style:
                TextStyle(color: Colors.grey.shade700, fontFamily: 'open_sans'),
          ))),
      DropdownMenuItem(
          value: "Tamil",
          child: Center(
              child: Text(
            "Tamil",
            style:
                TextStyle(color: Colors.grey.shade700, fontFamily: 'open_sans'),
          ))),
      DropdownMenuItem(
          value: "Malayalam",
          child: Center(
              child: Text(
            "Malayalam",
            style:
                TextStyle(color: Colors.grey.shade700, fontFamily: 'open_sans'),
          ))),
    ];
    return menuItems;
  }

  //function to add the users
  void addUser() async{
    if(userName.text.isEmpty || phoneNumber.text.isEmpty){
      showDialog(context: context, builder: (context) => ShowAlert(title: "Warning",content: "Please fill all the fields"));
    }
    else{
      if(isValidPhoneNumber(phoneNumber.text)==false){
        showDialog(context: context, builder: (context) => ShowAlert(title: "Warning",content: "Please enter valid phone number"));
      }
      else{
        showProgressDialog(context);
        String res = await Provider.of<Authentication>(context,listen:false).addOfflineUser(userName.text,phoneNumber.text,selectedValue);
        userName.clear();phoneNumber.clear();selectedValue = 'English';
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res)),
        );
      }
    }
  }

  void showProgressDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              color: Colors.black.withOpacity(0.5), // Darkened background
            ),
            const Positioned(
                child: CircularProgressIndicator(
                  color: Colors.green,
                )
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Padding(
        padding: const EdgeInsets.only(left: 20, right: 20, top: 20),
        child: Column(
          children: [
            InputButton(Name: "User Name", isPassField: false, con: userName),
            const SizedBox(
              height: 20,
            ),
            InputButton(
                Name: "Phone Number", isPassField: false, con: phoneNumber),
            const SizedBox(
              height: 20,
            ),
            DropdownButtonFormField(
                padding: EdgeInsets.all(3),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white54,
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(10), // Apply border radius
                    borderSide: BorderSide.none, // No border
                  ),
                ),
                elevation: 0,
                isDense: true,
                borderRadius: BorderRadius.circular(10),
                value: selectedValue,
                onChanged: (String? newValue) {
                  setState(() {
                    selectedValue = newValue!;
                  });
                },
                items: dropdownItems),
            const SizedBox(height: 20,),
            InkWellButton(onTap: addUser,color:const Color(0xFF181818),buttonName: "Add User",radius: 10,),
          ],
        ),
      ),
    );
  }
}
