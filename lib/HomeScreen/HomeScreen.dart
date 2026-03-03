import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  bool isLiked = false;
  bool isLoading = true;

  List<String> storyImages = [
    // "https://i.pravatar.cc/150?img=1",
    // "https://i.pravatar.cc/150?img=2",
    // "https://i.pravatar.cc/150?img=3",
    // "https://i.pravatar.cc/150?img=4",
  ];
// if images did not render use flutter run -d chrome --web-renderer=html to run on Terminal
  final List<Map<String, String>> posts = [
    {
      "profilePic": "https://randomuser.me/api/portraits/men/5.jpg",
      "username": "john_doe",
      "postImage":
          "https://plus.unsplash.com/premium_photo-1698344222674-ea00f790435b?q=80&w=2070&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D",
      "caption": "A beautiful day! ☀️"
    },
    {
      "profilePic": "https://randomuser.me/api/portraits/women/6.jpg",
      "username": "emma_watson",
      "postImage":
          "https://images.unsplash.com/photo-1517422361159-d84fd5600d22?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8N3x8NDAwKjQwMCUyMCUyMHdhdHNvbiUyMCUyMGltYWdlc3xlbnwwfHwwfHx8MA%3D%3D",
      "caption": "Exploring the city 🌆"
    },
  ];

  Future<void> fetchProducts() async {
    try {
      final response =
          await http.get(Uri.parse('https://fakestoreapi.com/products'));

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        setState(() {
          storyImages = data.map((item) => item['image'].toString()).toList();
          isLoading = false;
        });
      } else {
        throw Exception("Failed to load Images");
      }
    } catch (e) {
      print("Error: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 130,
            padding: EdgeInsets.symmetric(vertical: 10),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: storyImages.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: Colors.purpleAccent, width: 3),
                        ),
                        child: CircleAvatar(
                          radius: 35,
                          backgroundColor: Colors.grey.shade200,
                          child: ClipOval(
                            child: CachedNetworkImage(
                              imageUrl: storyImages[index],
                              fit: BoxFit.cover,
                              width: 70,
                              height: 70,
                              placeholder: (context, url) =>
                                  CircularProgressIndicator(),
                              errorWidget: (context, url, error) =>
                                  Icon(Icons.person, color: Colors.red),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        "User ${index + 1}",
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          //Post Section
          Column(
            children: posts.map((post) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    leading: CircleAvatar(
                      backgroundImage: NetworkImage(post["profilePic"]!),
                    ),
                    title: Text(post["username"]!,
                        style: TextStyle(color: Colors.white)),
                    subtitle:
                        Text("5 min ago", style: TextStyle(color: Colors.grey)),
                    trailing: Icon(Icons.more_vert, color: Colors.white),
                  ),
                  CachedNetworkImage(
                    imageUrl: post["postImage"]!,
                    fit: BoxFit.cover,
                    height: 300,
                    width: double.infinity,
                    placeholder: (context, url) => CircularProgressIndicator(),
                    errorWidget: (context, url, error) => Icon(
                      Icons.error,
                      color: Colors.red,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(10.0),
                    child: Row(
                      children: [
                        // Icon(Icons.favorite_border,
                        //     color: Colors.white, size: 28),
                        IconButton(
                          icon: Icon(
                            isLiked ? Icons.favorite : Icons.favorite_border,
                            color: isLiked ? Colors.red : Colors.white,
                            size: 28,
                          ),
                          onPressed: () {
                            setState(() {
                              isLiked = !isLiked;
                            });
                          },
                        ),
                        SizedBox(width: 10),
                        Icon(Icons.comment, color: Colors.white, size: 28),
                        SizedBox(width: 10),
                        Icon(Icons.send, color: Colors.white, size: 28),
                        Spacer(),
                        Icon(Icons.bookmark_border,
                            color: Colors.white, size: 28),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(
                          text: post["username"]!,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        TextSpan(
                          text: "${post["caption"]}",
                          style: TextStyle(
                            color: Colors.white,
                          ),
                        ),
                      ]),
                    ),
                  ),
                  SizedBox(height: 10),
                ],
              );
            }).toList(),
          )
        ],
      ),
    );
  }
}
