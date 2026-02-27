import 'package:farmtimesaver/http/loginauth.dart';
import 'package:farmtimesaver/pages/homepage.dart';
import 'package:farmtimesaver/pages/welcomepage.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';


void main() async {

  //initilise the hive flutter
  WidgetsFlutterBinding.ensureInitialized();

  final directory = await getApplicationDocumentsDirectory();
  Hive.init(directory.path);


  //opening the hive box
  var box = await Hive.openBox('Token');
  runApp(
      ChangeNotifierProvider(
          create: (context) => Authentication(),
          child: MyApp()
      )
  );
}

class MyApp extends StatefulWidget{
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  //variable for loading check and token check
  bool _isLoading = false;
  bool _isTokenValid = false;


  //handling the Token verify http hit and showing loading circle.
  Future<void> _tokenVerify() async {
    setState(() {
      _isLoading = true;
    });

    final success = await Provider.of<Authentication>(context, listen: false)
        .verifyToken();

    setState(() {
      _isTokenValid = success;
      _isLoading = false;
    });
  }


  //when the app runs loading the token from the database if present.
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<Authentication>(context, listen: false);
      auth.loadToken();
      _tokenVerify();
    });
  }



  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      //showing loading indicator
      home: _isLoading?Scaffold(
        body: Stack(
          children: [
            Container(
              child: const Center(
                child: CircularProgressIndicator(
                  color: Colors.green,
                ),
              ),
            ),
          ],
        )
      )

      //if the user token valid enter to the homepage or enter to the welcome page.
      :(_isTokenValid?HomePage():WelComePage())
    );
  }
}