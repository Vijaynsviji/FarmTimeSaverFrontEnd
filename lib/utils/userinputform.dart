import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../http/loginauth.dart';
import 'functions.dart';


class UserInputForm extends StatefulWidget{

  final bool? isDoctor;

  UserInputForm({super.key,required this.isDoctor});


  @override
  State<UserInputForm> createState() => _UserInputFormState();
}

class _UserInputFormState extends State<UserInputForm> {

  //text Controller for mobile number
  TextEditingController phoneNumber = TextEditingController();

  //user choose language.
  String language = "English";

  //language list
  final List<String> languages = [
    'English',
    'Kannada',
    'Hindi',
    'Telugu',
    'Tamil',
    'Malayalam',
  ];

  //on submit function
  void onSubmit() async{
      if(phoneNumber.text.isEmpty){
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Phone number is required')),
        );
      }
      else if(!isValidPhoneNumber(phoneNumber.text)){
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Enter valid phone number")),
        );
      }
      else if(widget.isDoctor!='true'){
        String response = await Provider.of<Authentication>(context,listen: false).updateUserProfile(phoneNumber.text, language);
        if(response=='true'){
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('update Successfull')),
          );
        }
        else{
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(response)),
          );
        }

      }
      else{
        String response = await Provider.of<Authentication>(context,listen: false).updateDoctorProfile(phoneNumber.text);
        if(response=='true'){
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('update Successfull')),
          );
        }
        else{
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(response)),
          );
        }
      }
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return SingleChildScrollView(
      child: AlertDialog(
        title: const Center(child: Text("User Input",style: TextStyle(fontFamily: "Open_sans",fontWeight: FontWeight.w600),)),
        content: Container(
          child: Column(
            children: [
              const SizedBox(height: 10,),

              //text field for phone number
              TextFormField(
                controller: phoneNumber,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: "Enter Phone Number",
                  hintStyle: TextStyle(color: Colors.grey.shade500,),
                ),
              ),

              //drop down for language. if the doctor do not show that.
              widget.isDoctor==false?Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: DropdownButton<String>(
                hint: const Text('Select Language'),
                elevation: 0,
                isExpanded: true,
                value: language,
                onChanged: (String? newValue) {
                  setState(() {
                    language = newValue!;
                  });
                },
                items: languages.map<DropdownMenuItem<String>>((String language) {
                  return DropdownMenuItem<String>(
                    value: language,
                    child: Text(language),
                  );
                }).toList(),
              ),
            ):const SizedBox(height: 0,width: 0,),

              //submit and cancel buttons.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(onPressed: (){
                    onSubmit();
                  }, child: const Text("Submit")),
                  TextButton(onPressed: (){
                    Navigator.of(context).pop();
                  }, child: const Text("Cancel")),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}