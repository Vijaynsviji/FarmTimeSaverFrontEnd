import 'package:farmtimesaver/common/mybookings.dart';
import 'package:farmtimesaver/UserUi/usermarketpage.dart';
import 'package:farmtimesaver/common/appointmentbase.dart';
import 'package:farmtimesaver/http/loginauth.dart';
import 'package:farmtimesaver/pages/welcomepage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:provider/provider.dart';

class UserHomePage extends StatefulWidget {
  @override
  State<UserHomePage> createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage> {

  //variable to store the current page value.
  int _currPage = 0;

  //using the common text style.
  static const textStyle = TextStyle(fontWeight: FontWeight.w600,fontFamily: 'Open_sans');


  //function to change the page value and using the set state to show changes.
  void _changeTab(int index){
    setState(() {
      _currPage = index;
    });
  }


  //List contains all the pages.
  final List _pages = [
    UserMarketPage(),
    Appointmentbase(),
    MyBookings(),
  ];

  List appBarTitles = [
    "MarketPlace",
    "Booking",
    "My Booking",
  ];


  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Consumer<Authentication>(
      builder: (context, AuthProvider, child) => Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          //based on current page changing the appbar title.
            title: Text(appBarTitles[_currPage],style: textStyle,textAlign: TextAlign.center,),
            backgroundColor: Colors.grey[300],
        ),

        drawer: Drawer(
          child: ListView(
            children: [

              //drawer header
              DrawerHeader(child: Column(
                children: [
                  const Icon(Icons.account_circle_sharp,size: 100,),
                  Text(AuthProvider.User['UserEmail'].toString()),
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
        body: _pages[_currPage],

        //Using Google navbar.
        bottomNavigationBar: GNav(
            onTabChange: (value) => _changeTab(value),
            tabBorderRadius: 20,
            tabBackgroundColor: Colors.white70,
            gap: 8,
            mainAxisAlignment: MainAxisAlignment.center,
            tabs: const [
              GButton(icon: Icons.pets,text: "Marketplace",),
              GButton( icon: Icons.hail,text: 'Vet Booking',),
              GButton(icon: Icons.list_alt,text: 'MyBooking'),
            ]),

      ),
    );
  }
}