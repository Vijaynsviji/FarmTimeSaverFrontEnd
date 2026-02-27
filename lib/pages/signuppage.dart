
import 'package:farmtimesaver/utils/alert.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';

import '../http/loginauth.dart';
import '../utils/inputbutton.dart';
import '../utils/functions.dart';

class SignupPage extends StatefulWidget{
  final Function()? onTap;

  SignupPage({
    required this.onTap,
});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {

  //TextControllers for Input Fields.
  TextEditingController name = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController password =  TextEditingController();
  TextEditingController confirmPassword = TextEditingController();



  //Boolean Variables for CheckBox of Both User And Doctor.
  bool user = false;
  bool docter = false;


  //Show Warning if the user Checked both User and Doctor CheckBox.
  void showWarning(String message){
    setState(() {
      showDialog(context: context, builder: (context) {
        return ShowAlert(title: "warning", content: message);
      },);
    });
  }


  //Variable And Function for the SignUP HTTP Request.
  bool _isLoading = false;
  void _singup(Function onTap) async {

    //checking all the field are filled.
    if(name.text.isNotEmpty && email.text.isNotEmpty && password.text.isNotEmpty && confirmPassword.text.isNotEmpty){

      //checking the email are valid.
      if(!isValidEmail(email.text)) showWarning("enter valid email");

      //checking the name is valid.
      else if(!isValidName(name.text)) showWarning("enter valid name");

      //checking password is longer than 6 charcter.
      else if(!isValidPassword(password.text)) showWarning("password size should \>6");

      //checking password are matching.
      else if(password.text!=confirmPassword.text ){
        showWarning("password not match");
      }

      //hitting http request to server.
      else{

        setState(() {
          _isLoading = true;
        });


        //hit the request.
        final success = await Provider.of<Authentication>(context, listen: false)
            .signup(name.text,email.text, password.text,docter);

        setState(() {
          _isLoading = false;
        });

        if (success=="true") {
           // Navigate to home
          onTap();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('signup Successfull.')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(success)),
          );
        }
      }
    }else{
      showWarning("fill all the fields");
    }
  }



  @override
  Widget build(BuildContext context) {
      return Scaffold(
          backgroundColor: const Color(0xFFFFFFFF),
          body: Stack(
            children: [Padding(
              padding: const EdgeInsets.all(20.0),
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: MediaQuery.of(context).size.height-40),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [

                      //Scaffold Header.
                      Container(
                        child: const Column(
                          children: [
                            Text("Create Account",style: TextStyle(color: Color(0xFF1F41BB),fontFamily: "Open_Sans",fontWeight: FontWeight.w900,fontSize: 35),),
                            SizedBox(height: 15,),
                            Text("create an account so you can explore all features!",style: TextStyle(color: Colors.black,fontSize: 17,fontWeight: FontWeight.w700,),textAlign: TextAlign.center,)
                          ],
                        ),
                      ),


                      //User Input Fields and SignUp Button.
                      Container(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            InputButton(Name: "Name",isPassField: false,con: name,),
                            const SizedBox(height: 20,),
                            InputButton(Name: "Email",isPassField: false,con: email,),
                            const SizedBox(height: 20,),
                            InputButton(Name: "Password",isPassField: true,con: password),
                            const SizedBox(height: 20,),
                            InputButton(Name: "Confirm Password",isPassField: true,con: confirmPassword),
                            const SizedBox(height: 30,),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  margin: const EdgeInsets.only(bottom:10),
                                  child: Row(

                                    children: [
                                      Checkbox(
                                        checkColor: Colors.greenAccent,
                                        activeColor: Colors.lightBlue,
                                        value: user,
                                        onChanged: (bool? value) {
                                          setState(() {
                                            user = value!;
                                          });
                                          if(user && docter) showWarning("Choose either user or docter");
                                        },
                                      ),
                                      const SizedBox(width: 10,),
                                      const Text("User"),
                                    ],
                                  ),
                                ),
                                Container(
                                  margin: const EdgeInsets.only(bottom:10,left: 15),
                                  child: Row(
                                    children: [
                                      Checkbox(
                                        checkColor: Colors.greenAccent,
                                        activeColor: Colors.lightBlue,
                                        value: docter,
                                        onChanged: (bool? value) {
                                          setState(() {
                                            docter = value!;
                                          });
                                          if(user && docter) showWarning("Choose either user or docter");
                                        },
                                      ),
                                      const SizedBox(width: 10,),
                                      const Text("Docter"),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            InkWell(
                              onTap: (){
                                _singup(widget.onTap as Function);
                                },
                                child: MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 15),
                                decoration: BoxDecoration(
                                color: const Color(0xFF1F41BB),
                                borderRadius: BorderRadius.circular(7),
                                ),
                                child: const Center(child: Text("Sign in",style: TextStyle(color: Colors.white,fontFamily: "Open_Sans",fontWeight: FontWeight.w600,fontSize: 17),)),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20,),
                            InkWell(
                              onTap: widget.onTap,
                              child: const MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: Text("Already an account",style: TextStyle(fontFamily: "Open_Sans",fontSize: 13,fontWeight: FontWeight.w700),)),
                            )
                          ],
                        ),

                      ),


                      //Google Sign in Option.
                      Container(
                        child: Column(
                          children: [
                            const Text("or continue with",style: TextStyle(fontFamily: "Open_Sans",fontSize: 13,fontWeight: FontWeight.w700,color: Color(0xFF1F41BB)),
                            ),
                            const SizedBox(height: 20,),
                            MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: Container(padding: const EdgeInsets.symmetric(vertical: 15,horizontal: 25),decoration: BoxDecoration(
                                  color:Colors.grey[300],
                                  borderRadius: BorderRadius.circular(10)
                              ), child:SvgPicture.asset("assets/images/google.svg",)),
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
              if (_isLoading)
                Container(
                  color: Colors.black.withOpacity(0.5), // Semi-transparent background
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: Colors.green,
                    ),
                  ),
                ),
          ])
      );
  }
}