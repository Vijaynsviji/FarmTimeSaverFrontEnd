

import 'package:farmtimesaver/marketplace/productClass.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ProductTile extends StatelessWidget{
  final Product product;

  ProductTile({
    super.key,
    required this.product,
});

  Future<void> openHttpLink(String url) async {
    final uri = Uri.parse("https://www.flipkart.com" + url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return InkWell(
      child:Container(
        padding: const EdgeInsets.all(10),
        decoration:BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          spacing: 5,
          children: [
            Expanded(
              child: ClipRRect(
                child: Image.network(
                  product.imageUrl,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Text(product.name,style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontFamily: 'Open_sans',),),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(product.price,style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Open_sans',),),
                Text('⚝ ${product.rating}',style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Open_sans',),textAlign: TextAlign.center,)
              ],
            ),
          ],
        ),
      ) ,
      onTap: (){
        openHttpLink(product.productUrl);
      },
    );
  }
  
}