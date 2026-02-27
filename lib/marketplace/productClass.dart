
//POJO class for the product.
class Product {
  final String name;
  final String price;
  final String imageUrl;
  final String productUrl;
  final String rating;
  final List productDetails;

  Product({
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.productDetails,
    required this.productUrl,
    required this.rating,
  });

  // Factory constructor to create a Product from a Map (JSON)
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      name: json['productName'],
      price: json['price'], // Ensure it's a double
      imageUrl: json['productImage'],
      productUrl : json['productLink'],
      rating: json['rating'],
      productDetails: json['productDetails'],
    );
  }
}
