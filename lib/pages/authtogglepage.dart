

import 'package:farmtimesaver/pages/loginpage.dart';
import 'package:farmtimesaver/pages/signuppage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AuthTogglePage extends StatefulWidget{
  final bool isLogin;

  AuthTogglePage({
    required this.isLogin,
});

  @override
  State<AuthTogglePage> createState() => _AuthTogglePageState();
}

class _AuthTogglePageState extends State<AuthTogglePage> {
  late bool isLogin;

  @override
  void initState() {
    super.initState();
    isLogin = widget.isLogin; // Set initial state from widget
  }

  // Function to toggle between login and signup pages
  void toggleAuthPage() {
    setState(() {
      isLogin = !isLogin; // Toggle the isLogin state
    });
  }

  @override
  Widget build(BuildContext context) {
      return isLogin?LoginPage(onTap: toggleAuthPage,):SignupPage(onTap: toggleAuthPage,);
  }
}