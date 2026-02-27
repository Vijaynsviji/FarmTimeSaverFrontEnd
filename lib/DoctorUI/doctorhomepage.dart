

import 'package:farmtimesaver/DoctorUI/adduser.dart';
import 'package:farmtimesaver/DoctorUI/appointmentlist.dart';
import 'package:farmtimesaver/common/appointmentbase.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:provider/provider.dart';

import '../http/loginauth.dart';
import '../pages/welcomepage.dart';

class DoctorHomePage extends StatefulWidget{
  @override
  State<DoctorHomePage> createState() => _DoctorHomePageState();
}

class _DoctorHomePageState extends State<DoctorHomePage> {
  //variable to store the current page value.
  int _currPage = 0;


  //function to change the page value and using the set state to show changes.
  void _changeTab(int index){
    setState(() {
      _currPage = index;
    });
  }


  //List contains all the pages.
  final List _pages = [
    Appointmentbase(),
    AddOfflineUser(),
  ];

  final List _pageTitle = [
    "Appointments",
    "AddOfflineUser"
  ];


  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Scaffold(
      resizeToAvoidBottomInset: false,
        appBar: AppBar(
          //based on current page changing the appbar title.
          title: Text(_pageTitle[_currPage],style: const TextStyle(fontWeight: FontWeight.w500,fontFamily: 'Open_sans'),textAlign: TextAlign.center,),
          backgroundColor: Colors.grey[300],
        ),
        drawer: Drawer(
            child: ListView(
              children: [
                //drawer header
                DrawerHeader(child: Column(
                  children: [
                    const Icon(Icons.account_circle_sharp,size: 100,),
                    Text(Provider.of<Authentication>(context,listen: false).User['UserEmail'].toString()),
                  ],
                )),

                //log out list tile
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text("Logout"),
                  onTap: (){
                    Provider.of<Authentication>(context,listen:false).deleteToken();
                    Navigator.of(context)
                        .pushAndRemoveUntil(
                      CupertinoPageRoute(
                        builder: (context) => WelComePage(),
                      ),
                          (_) => false,
                    );
                  },
                )
              ],
            ),
          ),
        backgroundColor: Colors.grey[300],

        bottomNavigationBar: GNav(
            onTabChange: (value) => _changeTab(value),
            tabBorderRadius: 20,
            tabBackgroundColor: Colors.white70,
            gap: 8,
            mainAxisAlignment: MainAxisAlignment.center,
            tabs: const [
              GButton(icon: Icons.calendar_month_sharp ,text: "Appointments",),
              //hail,
              GButton( icon: Icons.person_add_alt_rounded,text: "Add User",)
            ]),

        body:  _pages[_currPage],
      );
  }
}