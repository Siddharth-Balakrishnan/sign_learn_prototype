import 'package:flutter/material.dart';

class VideoPlaylistScreen extends StatefulWidget {
  const VideoPlaylistScreen({super.key});

  @override
  State<VideoPlaylistScreen> createState() => _VideoPlaylistScreenState();
}

class _VideoPlaylistScreenState extends State<VideoPlaylistScreen> {
  int _selectedIndex = 1;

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

  final List<Map<String, dynamic>> videoList = [
    {
      "title": "Language Essentials",
      "level": "Intermediate",
      "lessons": 28,
      "rating": 4.9,
      "duration": "6h 30min",
      "image": "assets/images/welcome_screen.png",
      "isFavorited": true,
      "route": '/languageEssentials',
    },
    {
      "title": "Numericals",
      "level": "Beginner",
      "lessons": 28,
      "rating": 4.9,
      "duration": "6h 30min",
      "image": "assets/images/welcome_screen.png",
      "isFavorited": true,
      "route": '/demo',
    },
    // ... (other video entries)
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue[200]!, Colors.blue[300]!, Colors.blue[400]!],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search now...',
                    prefixIcon: Icon(Icons.search),
                    suffixIcon: Icon(Icons.tune),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              // Categories chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Chip(label: Text('Alphabets')),
                    SizedBox(width: 8),
                    Chip(label: Text('Gujarati')),
                    SizedBox(width: 8),
                    Chip(label: Text('Maths')),
                    SizedBox(width: 8),
                    Chip(label: Text('Science')),
                    SizedBox(width: 8),
                    Chip(label: Text('Others')),
                  ],
                ),
              ),

              // Expanded video playlist scroll
              Expanded(
                child: ListView.builder(
                  itemCount: videoList.length,
                  itemBuilder: (context, index) {
                    return VideoListItem(videoData: videoList[index]);
                  },
                ),
              ),
            ],
          ),
        ),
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
      ),
    );
  }
}

class VideoListItem extends StatelessWidget {
  final Map<String, dynamic> videoData;

  const VideoListItem({super.key, required this.videoData});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.pushNamed(context, videoData['route']);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        videoData['title'],
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4),
                      Text(
                        '${videoData['level']} / ${videoData['lessons']} lessons',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.star, color: Colors.amber, size: 16),
                          SizedBox(width: 2),
                          Text(
                            videoData['rating'].toString(),
                            style: TextStyle(fontSize: 12),
                          ),
                          SizedBox(width: 10),
                          Text(
                            videoData['duration'],
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(
                  videoData['isFavorited'] ? Icons.favorite : Icons.favorite_border,
                  color: videoData['isFavorited'] ? Colors.red : Colors.grey,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
