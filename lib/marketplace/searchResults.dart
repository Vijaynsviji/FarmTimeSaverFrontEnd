import 'package:farmtimesaver/http/loginauth.dart';
import 'package:farmtimesaver/marketplace/productClass.dart';
import 'package:farmtimesaver/marketplace/productTile.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SearchResults extends StatefulWidget{
  final String searchString;

  SearchResults({
    super.key,
    required this.searchString,
});

  @override
  State<SearchResults> createState() => _SearchResultsState();
}

class _SearchResultsState extends State<SearchResults> {

  List<Product> productList = [];
  bool isLoading = false;

  void fetchProductList () async{
    setState(() {
      isLoading = true;
    });
    productList = await Provider.of<Authentication>(context,listen: false).searchProductList(widget.searchString);
    print(productList);
    setState(() {
      isLoading = false;
    });
  }


  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchProductList();
  }


  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Scaffold(
      backgroundColor: Colors.grey[300],
      appBar: AppBar(
        backgroundColor: Colors.grey[300],
        title: Text(widget.searchString,style:const TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: 'Open_sans',),),
        elevation: 0,
      ),
      body: isLoading
          ? const Padding(
        padding:  EdgeInsets.only(top: 20),
        child: Center(child: CircularProgressIndicator(
          color: Colors.green,
        )),
      )  // Show loader while fetching
          : SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 20),
            child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, // 2 items per row
            childAspectRatio: 0.65,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15, // Adjust the ratio as needed
                    ),
                    itemCount: productList.length,
                    itemBuilder: (context, index) {
            return ProductTile(product: productList[index]);
                    },
                  ),
          )
    );
  }
}