

import 'package:farmtimesaver/http/loginauth.dart';
import 'package:farmtimesaver/pages/homepage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';

import '../utils/alert.dart';
import '../utils/functions.dart';
import '../utils/inputbutton.dart';

class LoginPage extends StatefulWidget{
  final Function()? onTap;

  LoginPage({
    required this.onTap,
});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  //TextControllers for Input Fields.
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();


  //Show Warning if the user Checked both User and Doctor CheckBox.
  void showWarning(String message){
    setState(() {
      showDialog(context: context, builder: (context) {
        return ShowAlert(title: "warning", content: message);
      },);
    });
  }


  //Variable And Function for the Login HTTP Request.
  bool _isLoading = false;
  void _login() async {
    //checking all the field are filled.
    if(email.text.isNotEmpty && password.text.isNotEmpty){

      //checking the email are valid.
      if(!isValidEmail(email.text)) {
        showWarning("enter valid email");
      } else if(!isValidPassword(password.text)) {
        showWarning("password size should \>6");
      }


      //hitting http request to server.
      else{

        setState(() {
          _isLoading = true;
        });

        final success = await Provider.of<Authentication>(context, listen: false)
            .login(email.text, password.text);

        setState(() {
          _isLoading = false;
        });

        if (success=='true') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => HomePage()),
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Login Successfull')),
          );// Navigate to home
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
    // TODO: implement build
    return Scaffold(
        backgroundColor: const Color(0xFFFFFFFF),
          body: Stack(
            children: [Padding(
              padding: const EdgeInsets.all(20.0),
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: MediaQuery.of(context).size.height-40),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [

                      //Scaffold Heading
                      Container(
                        child: const Column(
                          children: [
                            Text("Login here",style: TextStyle(color: Color(0xFF1F41BB),fontFamily: "Open_Sans",fontWeight: FontWeight.w800,fontSize: 35),),
                            SizedBox(height: 15,),
                            Text("Welcome back you\'ve been missed!",style: TextStyle(color: Colors.black,fontSize: 18,fontWeight: FontWeight.w700,),textAlign: TextAlign.center,)
                          ],
                        ),
                      ),


                      //User Input Fields and Login Button.
                      Container(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            InputButton(Name: "Email",isPassField: false,con: email,),
                            const SizedBox(height: 20,),
                            InputButton(Name: "Password",isPassField: true,con: password),
                            const SizedBox(height: 20,),
                            Align(alignment: Alignment.centerRight,
                                child: TextButton(onPressed: (){}, child: const Text("Forgot your password?",style: TextStyle(fontFamily: "Open_Sans",fontSize: 13,fontWeight: FontWeight.w700,color: Color(0xFF1F41BB))),)),
                            const SizedBox(height: 20,),
                            InkWell(
                              onTap: _login,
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
                                  child: Text("Create new account",style: TextStyle(fontFamily: "Open_Sans",fontSize: 13,fontWeight: FontWeight.w700),)),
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

            //Loading feature to show user loading...
            if (_isLoading)
              Container(
                color: Colors.black.withOpacity(0.5), // Semi-transparent background
                child: const Center(
                  child: CircularProgressIndicator(
                    color: Colors.green,
                  ),
                ),
              ),
          ]
          )
    );
  }
}