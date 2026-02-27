import 'package:farmtimesaver/http/loginauth.dart';
import 'package:farmtimesaver/marketplace/categoriesTile.dart';
import 'package:farmtimesaver/marketplace/productTile.dart';
import 'package:farmtimesaver/marketplace/searchResults.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class UserMarketPage extends StatefulWidget {
  @override
  State<UserMarketPage> createState() => _UserMarketPageState();
}

class _UserMarketPageState extends State<UserMarketPage> {
  //list of top categories
  List<String> searchKeywords = [
    "dogfood",
    "catfood",
    "leash",
    "harness",
    "animal shampoo",
    "cage",
    "animal brush",
    "seed",
    "saddle",
    "feeder",
    "treats",
    "aquarium",
    "litter",
    "collar",
    "scratcher"
  ];
  TextEditingController searchText = TextEditingController();

  bool isLoading = false;

  Future<void> fetchProducts(String searchString) async{
    setState(() {
      isLoading = true;
    });

    String res = await Provider.of<Authentication>(context,listen:false).fetchProductList(searchString);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res)),
    );
    setState(() {
      isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    if(Provider.of<Authentication>(context,listen: false).isProductFetched==false){
      fetchProducts(searchKeywords[0]);
      Provider.of<Authentication>(context,listen: false).isProductFetched = true;
    }

  }

  //open searchResult page
  void openSearchResult() {
    FocusScope.of(context).unfocus(); // Hide keyboard and remove focus
    String searchValue = searchText.text;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => SearchResults(searchString: searchValue),
    ));
    searchText.clear();
  }



  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Consumer<Authentication>(
      builder: (context, authProvider, child) =>
      SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Padding(
          padding: const EdgeInsets.only(right: 15, left: 15, top: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              //search bar
              Row(
                children: [Expanded(
                  child: TextFormField(
                    controller: searchText,
                    autofocus: false,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white70,
                      hintText: "Search",
                      hintStyle: TextStyle(color: Colors.grey[500]),
                      border: OutlineInputBorder(
                        borderSide: BorderSide.none,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                  InkWell(
                  onTap: openSearchResult,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color:  const Color(0XFF1d1d1d),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.search_sharp,color:Colors.white,size: 40,opticalSize: 5,),
                    ),
                  )
              ]
              ),

              const SizedBox(
                height: 15,
              ),

              const Text(
                "Top Categories",
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Open_sans',
                    fontSize: 18),
              ),

              const SizedBox(
                height: 15,
              ),

              //creating the list of top categories.
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(
                    searchKeywords.length,
                    (index) => InkWell(
                      onTap: () async{
                          authProvider.setActiveIndex(index);
                          await fetchProducts(searchKeywords[index]);
                      },
                      child: CategoriesTiles(
                        Name: searchKeywords[index],
                        isActive: index == authProvider.activeIndex,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 15,),

              isLoading
                  ? const Padding(
                    padding:  EdgeInsets.only(top: 20),
                    child: Center(child: CircularProgressIndicator(
                                    color: Colors.green,
                                  )),
                  )  // Show loader while fetching
                  : GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // 2 items per row
                  childAspectRatio: 0.65,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15, // Adjust the ratio as needed
                ),
                itemCount: authProvider.productList.length,
                itemBuilder: (context, index) {
                  return ProductTile(product: authProvider.productList[index]);
                },
              )

            ],
          ),
        ),
      ),
    );
  }
}
