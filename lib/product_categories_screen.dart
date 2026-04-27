
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ProductCategoriesScreen extends StatefulWidget {
  const ProductCategoriesScreen({super.key});

  @override
  State<ProductCategoriesScreen> createState() => _ProductCategoriesScreenState();
}

class _ProductCategoriesScreenState extends State<ProductCategoriesScreen> {
  // for fetch categories items
  bool isLoading = true;
  String selectedCategories = "All";
  List<String> mycategories = [];
  List<dynamic> products = [];
  Future<void> fetchCategories() async {
    Uri url = Uri.parse("https://dummyjson.com/products");
    try{
      final response = await http.get(url);
      final List<dynamic> data = jsonDecode(response.body)["products"]; // name must be same as api otherwise it will give an error
      final List<String> fetchedCategories = ["All"]; // first we display all the api data in all categories section
      for(var product in data){
        final String category = product["category"];
        if(!fetchedCategories.contains(category)){
          fetchedCategories.add(category);
        }
      }
      setState(() {
        mycategories = fetchedCategories;
        isLoading = false;
      });
    } catch (e) {
      print(e.toString());
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    fetchCategories();
    fetchCategoriesProduct("All");
    // TODO: implement initState
    super.initState();
  }
  // for fetchin categories
  Future<void> fetchCategoriesProduct(String category) async {
    Uri url = Uri.parse("https://dummyjson.com/products");
    try{
      final response = await http.get(url);
      final List<dynamic> data = jsonDecode(response.body)["products"]; // name must be same as api otherwise it will give an error
      final List<dynamic> categoriesProducts = []; // first we display all the api data in all categories section
      for(var product in data){
        final String productCategory = product["category"];
        if(category == "All" || productCategory == category){
          categoriesProducts.add(product);
        }
      }
      setState(() {
        products = categoriesProducts;
        selectedCategories = category; // category taking as a parameter
        isLoading = false;
      });
    } catch (e) {
      print(e.toString());
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Separate Categories From API "),
      ),
      body: isLoading ?
      Center(child: CircularProgressIndicator()) :
      Column(
        children: [
          SizedBox(
            height: 60,
            child: ListView.builder(
              itemCount: mycategories.length,
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, index) {
                final category = mycategories[index];
                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: GestureDetector(
                      onTap: (){
                        fetchCategoriesProduct(category);
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color:  category == selectedCategories ? Colors.blue : Colors.grey
                        ),
                        child: Center(
                          child: Text(category,
                              style: TextStyle(
                                fontWeight: category == selectedCategories ?
                                FontWeight.bold :
                                FontWeight.normal,
                                color: Colors.black,
                                fontSize: 18,
                              ),
                          ),
                        ),
                      ),
                    ),
                  );
                },),
          ),
          Expanded(
              child: ListView.builder(
                itemCount: products.length,
                  itemBuilder: (context, index) {
                  final product = products[index];
                    return ListTile(
                      leading: Container(
                        height: 70,
                        width: 80,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          image: DecorationImage(image: NetworkImage(product["thumbnail"])),
                        ),
                      ),
                      title: Text(product["title"],
                        style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                      ),
                      subtitle: Text("\$${product["price"]}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold
                        ),
                      ),
                    );
                  },))
        ], // now we make when user click to all it will select all item when it will click to category it will select category items
      ),
    );
  }
}

