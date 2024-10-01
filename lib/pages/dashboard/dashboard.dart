import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Dashboard extends StatefulWidget {
  @override
  _DashboardState createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    int _selectedIndex = 0;

    void _onItemTapped(int index) {
      String routeName;

      switch (index) {
        case 0:
          routeName = '/dashboard';
          break;
        case 1:
          routeName = '/videolist';
          break;
        case 2:
          routeName = '/quicktranslate';
          break;
        case 3:
          routeName = '/profile';
          break;
        default:
          routeName = '/dashboard'; // Default route
          break;
      }

      // Update the selected index and navigate
      setState(() {
        _selectedIndex = index;
      });
      Navigator.pushReplacementNamed(context, routeName);
    }

    void _showPreviewBox(
        BuildContext context,
        String title,
        String lessonCount,
        String duration,
        double rating,
        String description,
        String lessonRoute) {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (BuildContext context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            title: Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins',
                color: Colors.black,
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Lesson description
                  Text(
                    description,
                    style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Poppins',
                        color: Colors.grey[700]),
                  ),
                  SizedBox(height: 20),

                  // Lesson count and duration
                  Text(
                    'Lessons: $lessonCount',
                    style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Poppins',
                        color: Colors.grey[700]),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Duration: $duration',
                    style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Poppins',
                        color: Colors.grey[700]),
                  ),
                  SizedBox(height: 10),

                  // Rating
                  Row(
                    children: [
                      Icon(
                        Icons.star,
                        color: Colors.yellow,
                        size: 16,
                      ),
                      SizedBox(width: 4),
                      Text(
                        rating.toString(),
                        style: TextStyle(
                            color: Colors.black, fontFamily: 'Poppins'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: <Widget>[
              TextButton(
                child: Text(
                  'Proceed',
                  style: TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context); // Close the popup
                  Navigator.pushNamed(
                      context, lessonRoute); // Navigate to another page
                },
              ),
              TextButton(
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context); // Close the popup
                },
              ),
            ],
          );
        },
      );
    }

    return Scaffold(
        resizeToAvoidBottomInset: true,
        body: Stack(
          children: [
            // Gradient background for the whole screen
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.blue[200]!,
                    Colors.blue[300]!,
                    Colors.blue[400]!,
                  ],
                ),
              ),
            ),

            // If user is signed in, show content; otherwise, show 'not signed in' message
            if (user != null)
              SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 40),

                    // Greeting Text (Hi, User)
                    Text(
                      "Hi, " + (user?.email ?? 'Guest'),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      "Find your lessons today!",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        fontFamily: 'Poppins',
                      ),
                    ),

                    SizedBox(height: 20),

                    // Search bar
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.search, color: Colors.grey),
                                SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    decoration: InputDecoration(
                                      border: InputBorder.none,
                                      hintText: 'Search now...',
                                      hintStyle: TextStyle(color: Colors.grey),
                                    ),
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        IconButton(
                          icon: Icon(Icons.tune_rounded, color: Colors.white),
                          onPressed: () {
                            debugPrint("Settings pressed");
                          },
                        ),
                      ],
                    ),

                    SizedBox(height: 20),

                    // Progress bar
                    Center(
                      child: Container(
                        padding: EdgeInsets.all(25),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.blue.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your Progress',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            SizedBox(height: 10),
                            Center(
                              child: Image(
                                image: AssetImage(
                                    "assets/images/StartUp/sign_lang_logo.png"),
                                height: 50,
                                width: 50,
                              ),
                            ),
                            SizedBox(height: 10),
                            LinearProgressIndicator(
                              borderRadius: BorderRadius.circular(8),
                              value: 0.6,
                              backgroundColor: Colors.grey[300],
                              color: Colors.green,
                              minHeight: 15,
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 20),

                    // Popular lessons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Popular lessons",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(context, '/videoslist');
                          },
                          child: Text(
                            "See All",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.blue,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 10),

                    // Horizontal Scroll View for Lessons
                    Container(
                      height: MediaQuery.of(context).size.height * 0.25,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          GestureDetector(
                            onTap: () {
                              debugPrint("Tapped on Sign Alphabets lesson");
                              _showPreviewBox(
                                  context,
                                  "Sign Alphabets",
                                  // Title of the lesson
                                  "28 lessons",
                                  // Lesson count
                                  "2h 30min",
                                  // Duration
                                  4.9,
                                  "**Sign Language Numbers** is a visual guide to counting. Learn the signs for numbers step-by-step and practice using them in everyday conversations Rating",
                                  '/talkBack');
                            },
                            child: LessonCard(
                              title: "Sign Alphabets",
                              imageUrl: "assets/images/apple.png",
                              lessonCount: "28 lessons",
                              duration: "2h 30min",
                              rating: 4.9,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              debugPrint(
                                  "Tapped on Communication Skills lesson");
                              Navigator.pushNamed(context, '/talkBack');
                            },
                            child: LessonCard(
                              title: "Communication Skills",
                              imageUrl: "assets/images/apple.png",
                              lessonCount: "20 lessons",
                              duration: "8h 30min",
                              rating: 4.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else
              Center(
                child: Text("User not signed in"),
              ),
          ],
        ),
        bottomNavigationBar: ClipRRect(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            backgroundColor: Colors.white.withOpacity(0.8),
            elevation: 50,
            showSelectedLabels: false,
            showUnselectedLabels: false,
            selectedItemColor: Colors.black,
            unselectedItemColor: Colors.grey[700],
            type: BottomNavigationBarType.fixed,
            items: [
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: '',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.school),
                label: '',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.file_copy),
                label: '',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: '',
              ),
            ],
          ),
        ));
  }
}

class LessonCard extends StatelessWidget {
  final String title;
  final String imageUrl;
  final String lessonCount;
  final String duration;
  final double rating;

  const LessonCard({
    required this.title,
    required this.imageUrl,
    required this.lessonCount,
    required this.duration,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.6,
      margin: EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                image: DecorationImage(
                  image: AssetImage(imageUrl),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  lessonCount,
                  style: TextStyle(color: Colors.grey, fontFamily: 'Poppins'),
                ),
                SizedBox(height: 4),
                Text(
                  duration,
                  style: TextStyle(color: Colors.grey, fontFamily: 'Poppins'),
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.star, color: Colors.yellow, size: 16),
                    SizedBox(width: 4),
                    Text(
                      rating.toString(),
                      style:
                          TextStyle(color: Colors.black, fontFamily: 'Poppins'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
