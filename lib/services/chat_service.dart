import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:minimal_chat_app/model/message.dart';

class ChatService {
  //create an instance of Firebase FireStore.
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  //To get all the user from firestore.
  Stream<List<Map<String, dynamic>>> getAllUser() {
    return _firestore.collection('Users').snapshots().map((snapshot) {
      return snapshot.docs.map((data) {
        final user = data.data();

        return user;
      }).toList();
    });
  }

  //To send a message

  Future<void> sendMessage({
    required String receiverId,
    required String sendingMessage,
  }) {
    final senderId = _auth.currentUser!.uid;
    final senderMail = _auth.currentUser!.email;
    final timeStamp = Timestamp.now();

    //create a message
    MessageModel message = MessageModel(
      senderId: senderId,
      senderMail: senderMail!,
      receiverId: receiverId,
      message: sendingMessage,
      timeStamp: timeStamp.toString(),
    );

    //create a unique id for chatrooms
    List<String> ids = [senderId, receiverId];
    ids.sort();
    String chatRoomId = ids.join("_");

    return _firestore
        .collection('chat_rooms')
        .doc(chatRoomId)
        .collection('message')
        .add(message.toMap());
  }

  //To get all the message
  Stream<QuerySnapshot> getAllMessage({
    required String senderID,
    required String receiverID,
  }) {
    //create a unique id for chatrooms
    List<String> ids = [senderID, receiverID];
    ids.sort();
    String chatRoomId = ids.join("_");
    return _firestore
        .collection('chat_rooms')
        .doc(chatRoomId)
        .collection('message')
        .orderBy('timeStamp', descending: false)
        .snapshots();
  }
}
