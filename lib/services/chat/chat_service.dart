import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:demo_chat/model/message_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  // get instance of firestore DB & auth ..
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // get user stream
  Stream<List<Map<String, dynamic>>> getUserStream() {
    return _firestore.collection('Users').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        // go thorugh each Individual user
        final user = doc.data();
        return user;
      }).toList();
    });
  }

  // send message
  Future<void> sendMessage(
    String reciverId,
    String message, {
    File? audioFile,
  }) async {
    // get current user info
    final String currentUserId = _auth.currentUser!.uid;
    final String currentUserEmail = _auth.currentUser!.email!;
    final Timestamp timestamp = Timestamp.now();

    // Upload voice note if audio file is provided

    // Create new message
    MessageModel newMessage = MessageModel(
      senderId: currentUserId,
      senderEmail: currentUserEmail,
      reciverId: reciverId,
      message: message,
      timestamp: timestamp,
    );

    // Construct chat room ID
    List<String> ids = [currentUserId, reciverId];
    ids.sort();
    String chatRoomID = ids.join('_');

    // Send message to Firestore
    await _firestore
        .collection('chat_room')
        .doc(chatRoomID)
        .collection('messages')
        .add(newMessage.toMap());
  }

  // get message
  Stream<QuerySnapshot> getMessages(String userId, otherUserID) {
    // construct a chatroom id for two user
    List<String> ids = [userId, otherUserID];
    ids.sort();
    String chatRoomID = ids.join('_');

    return _firestore
        .collection('chat_room')
        .doc(chatRoomID)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots();
  }

  // delete message
  Future<void> deleteMessage(String reciverId, messageId) async {
    final String currentUserId = _auth.currentUser!.uid;

    List<String> ids = [currentUserId, reciverId];
    ids.sort();
    String chatRoomId = ids.join('_');

    await _firestore
        .collection('chat_room')
        .doc(chatRoomId)
        .collection('messages')
        .doc(messageId)
        .delete();
  }

  // Update the message
  Future<void> updateMessage(String reciverId, messageId, newMessage) async {
    final String currentUserId = _auth.currentUser!.uid;

    List<String> ids = [currentUserId, reciverId];
    ids.sort();
    String chatRoomId = ids.join('_');

    await _firestore
        .collection('chat_room')
        .doc(chatRoomId)
        .collection('messages')
        .doc(messageId)
        .update({'message': newMessage});
  }
}
