
import 'package:farmtimesaver/pages/authtogglepage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';


import '../utils/buttons.dart';

class WelComePage extends StatefulWidget{
  @override
  State<WelComePage> createState() => _WelComePageState();
}

class _WelComePageState extends State<WelComePage> {



  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [

            //Image
            Image.asset('assets/images/welcomeimage.png'),

            //Scaffold Heading
            Container(
              child: const Column(
                children: [
                  Text("Welcome to FarmTime Saver!",style: TextStyle(fontSize: 30,fontFamily: "Open_Sans",fontWeight: FontWeight.w700,color: Color(0xFF1F41BB)),textAlign: TextAlign.center,),
                  SizedBox(height: 20,),
                  Text("Discover Smarter Veterinary Scheduling",style: TextStyle(fontFamily: "Open_Sans",fontWeight: FontWeight.w700),),
                ]
              ),
            ),

            //Login and Sign Up button
            Container(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,

                children: [
                  Buttons(Name: "Login",buttonColor: const Color(0xFF1F41BB),textColor: Colors.white,onPressed: (){
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => AuthTogglePage(isLogin: true)),
                    );
                  },),
                  const SizedBox(
                    width: 40,
                  ),
                  Buttons(Name: "Register", buttonColor: const Color(0xFFFFFFFF),textColor: Colors.black,onPressed: (){
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => AuthTogglePage(isLogin: false)),
                    );
                  },),
                ],
              ),
            )
          ],
        ),
      )
    );
  }
}