
import 'package:farmtimesaver/DoctorUI/doctorhomepage.dart';
import 'package:farmtimesaver/UserUi/userhomepage.dart';
import 'package:farmtimesaver/http/loginauth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget{
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  //user email
  bool _isDocter = false;

  //get the user email from the Authentication to show here
  void getUser() {
    _isDocter = Provider.of<Authentication>(context, listen: false).User['isDoc'] as bool ;
  }


  @override
  void initState(){
    getUser();
    super.initState();
  }


  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: !_isDocter?UserHomePage():DoctorHomePage(),
    );
  }
}