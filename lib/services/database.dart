import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sign_learn_prototype/VideoDataModel.dart';
import 'dart:convert';
import 'package:flutter/services.dart';

class DatabaseService {
  // Collection References
  final CollectionReference _videoCollection =
      FirebaseFirestore.instance.collection('videos');
  final CollectionReference _lessonCollection =
      FirebaseFirestore.instance.collection('lessons');
  final CollectionReference _userCollection =
      FirebaseFirestore.instance.collection('users');
  final CollectionReference _contentCollection =
      FirebaseFirestore.instance.collection('lesson_content');

  // --- User Profile & Progress ---

  // Create or update user profile with extra stats (name, age, gender)
  Future<void> syncUserProfile(User user,
      {Map<String, dynamic>? extraData}) async {
    Map<String, dynamic> data = {
      'uid': user.uid,
      'email': user.email,
      'lastLogin': FieldValue.serverTimestamp(),
    };

    if (extraData != null) {
      data.addAll(extraData);
    }

    await _userCollection.doc(user.uid).set(data, SetOptions(merge: true));
  }

  // Get user data
  Stream<DocumentSnapshot> getUserData(String uid) {
    return _userCollection.doc(uid).snapshots();
  }

  // Mark lesson as complete and award points
  Future<void> completeLesson(String uid, String lessonId) async {
    await _userCollection.doc(uid).set({
      'completedLessons': FieldValue.arrayUnion([lessonId]),
      'totalPoints': FieldValue.increment(100),
      'lessonsCompleted': FieldValue.increment(1),
    }, SetOptions(merge: true));
  }

  // Mark video as watched
  Future<void> completeVideo(String uid, int videoId) async {
    await _userCollection.doc(uid).set({
      'watchedVideos': FieldValue.arrayUnion([videoId]),
      'totalPoints':
          FieldValue.increment(20), // Award 20 points for watching a video
    }, SetOptions(merge: true));
  }

  // Update learning path progress
  Future<void> updateLearningPath(
      String uid, String nodeId, String status) async {
    await _userCollection.doc(uid).set({
      'learningPath': {
        nodeId: status,
      }
    }, SetOptions(merge: true));
  }

  // Add achievement
  Future<void> addAchievement(String uid, String achievementId) async {
    await _userCollection.doc(uid).set({
      'achievements': FieldValue.arrayUnion([achievementId]),
    }, SetOptions(merge: true));
  }

  // Update streak logic
  Future<void> updateStreak(String uid) async {
    var doc = await _userCollection.doc(uid).get();
    if (!doc.exists) return;
    var data = doc.data() as Map<String, dynamic>;

    Timestamp? lastLogin = data['lastLogin'] as Timestamp?;
    int currentStreak = data['streak'] ?? 0;

    if (lastLogin != null) {
      DateTime lastDate = lastLogin.toDate();
      DateTime now = DateTime.now();
      int diff = now.difference(lastDate).inDays;

      if (diff == 1) {
        currentStreak++;
      } else if (diff > 1) {
        currentStreak = 1;
      }
    } else {
      currentStreak = 1;
    }

    await _userCollection.doc(uid).set({
      'streak': currentStreak,
      'lastLogin': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // Check if lesson is completed
  Future<bool> isLessonCompleted(String uid, String lessonId) async {
    var doc = await _userCollection.doc(uid).get();
    if (!doc.exists) return false;
    var data = doc.data() as Map<String, dynamic>;
    List completed = data['completedLessons'] ?? [];
    return completed.contains(lessonId);
  }

  // Check if video is watched
  Future<bool> isVideoWatched(String uid, int videoId) async {
    var doc = await _userCollection.doc(uid).get();
    if (!doc.exists) return false;
    var data = doc.data() as Map<String, dynamic>;
    List watched = data['watchedVideos'] ?? [];
    return watched.contains(videoId);
  }

  // --- Lesson Content ---

  // Get specific content for a lesson
  Future<Map<String, dynamic>?> getLessonContent(String lessonTitle) async {
    var query = await _contentCollection
        .where('title', isEqualTo: lessonTitle)
        .limit(1)
        .get();
    if (query.docs.isEmpty) return null;
    return query.docs.first.data() as Map<String, dynamic>;
  }

  // --- Upload initial data from JSON to Firestore ---
  Future<void> uploadInitialData() async {
    try {
      // 1. Upload Video List
      final String videoJsonData =
          await rootBundle.loadString('assets/jsonFile/videolist.json');
      final List<dynamic> videos = json.decode(videoJsonData);

      for (var video in videos) {
        await _videoCollection.doc(video['id'].toString()).set(video);
      }

      // 2. Upload Lesson Groups
      final String lessonJsonData =
          await rootBundle.loadString('assets/jsonFile/lesson_data.json');
      final List<dynamic> lessons = json.decode(lessonJsonData);

      for (var lesson in lessons) {
        await _lessonCollection.doc(lesson['title']).set(lesson);
      }

      // 3. Generate Mock Lesson Content
      await _generateMockContent();

      print("Data uploaded successfully!");
    } catch (e) {
      print("Error uploading data: $e");
    }
  }

  Future<void> _generateMockContent() async {
    List<Map<String, dynamic>> mockContent = [
      {
        'title': 'Sign Alphabets',
        'description':
            'Master the 26 letters of the alphabet in sign language. This is the foundation of fingerspelling.',
        'steps': [
          {
            'title': 'Introduction',
            'content': 'Finger-spelling is vital for names and places.'
          },
          {
            'title': 'The Vowels',
            'content': 'A, E, I, O, U are the easiest to start with.'
          },
          {
            'title': 'Common Consonants',
            'content': 'Learn B, C, and D positions next.'
          },
          {
            'title': 'Practice Session',
            'content': 'Try signing your own name letter by letter.'
          }
        ],
        'id': 'alphabets_101'
      },
      {
        'title': 'Communication Skills',
        'description':
            'Learn how to express basic needs and feelings using conversation signs.',
        'steps': [
          {
            'title': 'Greetings',
            'content': 'Hello, Welcome, and Good Morning.'
          },
          {
            'title': 'Questions',
            'content': 'How are you? and What is your name?'
          },
          {'title': 'Gratitude', 'content': 'Thank you and You are welcome.'},
          {'title': 'Feelings', 'content': 'Happy, Sad, Angry, and Excited.'}
        ],
        'id': 'communication_201'
      },
      {
        'title': 'Talk-back',
        'description':
            'Communication exercises for real-world scenarios including emergencies.',
        'steps': [
          {'title': 'Emergency', 'content': 'Help, Doctor, and Call 911.'},
          {'title': 'Direction', 'content': 'Left, Right, and Straight.'},
          {'title': 'Shopping', 'content': 'Price, Buy, and Cheap/Expensive.'}
        ],
        'id': 'talkback_301'
      },
      {
        'title': 'Sign Language Practices',
        'description':
            'Deep dive into everyday sign language etiquette and cultural practices.',
        'steps': [
          {
            'title': 'Eye Contact',
            'content': 'In D/deaf culture, eye contact is essential.'
          },
          {
            'title': 'Attention Getting',
            'content': 'Waving or light tapping is appropriate.'
          },
          {
            'title': 'Spatial Awareness',
            'content': 'Using the space around you to describe locations.'
          }
        ],
        'id': 'practices_401'
      }
    ];

    for (var content in mockContent) {
      await _contentCollection.doc(content['id']).set(content);
    }
  }

  // --- Fetch Videos from Firestore ---
  Stream<List<VideoDataModel>> getVideos() {
    return _videoCollection.orderBy('id').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return VideoDataModel.fromJson(doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  // --- Fetch Lessons from Firestore ---
  Stream<List<Map<String, dynamic>>> getLessons() {
    return _lessonCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return doc.data() as Map<String, dynamic>;
      }).toList();
    });
  }
}
