import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:demo_chat/components/my_textfield.dart';
import 'package:demo_chat/media/upload_to_cloud.dart';
import 'package:demo_chat/services/chat/auth/auth_service.dart';
import 'package:demo_chat/services/chat/chat_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sound/flutter_sound.dart';

class ChatPage extends StatefulWidget {
  final String reciverEmail;
  final String reciverID;
  const ChatPage({
    required this.reciverEmail,
    required this.reciverID,
    super.key,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final messageController = TextEditingController();
  final _authServices = AuthService();
  final _chatServices = ChatService();
  final recorder = FlutterSoundRecorder();
  bool isRecording = false;

  @override
  void initState() {
    super.initState();
    initRecorder();
  }

  Future<void> initRecorder() async {
    await recorder.openRecorder();
    await recorder.setSubscriptionDuration(const Duration(milliseconds: 500));
  }

  @override
  void dispose() {
    messageController.dispose();
    recorder.closeRecorder();
    super.dispose();
  }

  void sendTextMessage() async {
    if (messageController.text.isNotEmpty) {
      await _chatServices.sendMessage(
        widget.reciverID,
        messageController.text.trim(),
      );
      messageController.clear();
    }
  }

  Future<void> sendVoiceMessage(File audioFile) async {
    try {
      final audioUrl = await uploadVoiceToCloudinary(audioFile);
      if (audioUrl!.isNotEmpty) {
        await _chatServices.sendMessage(widget.reciverID, audioUrl);
      }
    } catch (e) {
      print("Audio Upload Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.reciverEmail)),
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [Expanded(child: _buildMessageList()), _buildMessageInput()],
      ),
    );
  }

  Widget _buildMessageList() {
    String senderID = _authServices.getCurrentUser()!.uid;
    return StreamBuilder(
      stream: _chatServices.getMessages(senderID, widget.reciverID),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Text('Error');
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Text('Loading...');
        }
        return ListView(
          children:
              snapshot.data!.docs
                  .map((doc) => _buildMessageItem(context, doc))
                  .toList(),
        );
      },
    );
  }

  Widget _buildMessageItem(BuildContext context, DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    bool isCurrentUser =
        data['senderId'] == _authServices.getCurrentUser()!.uid;

    final isAudioMessage = data['message'].toString().contains(
      'res.cloudinary.com',
    );

    return GestureDetector(
      onLongPress: () => _showMessageOptions(context, doc),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisAlignment:
              isCurrentUser ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width - 80,
              ),
              child: Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  color: isCurrentUser ? Colors.grey[900] : Colors.grey[300],
                  borderRadius: BorderRadius.circular(12),
                ),
                child:
                    isAudioMessage
                        ? IconButton(
                          icon: const Icon(Icons.play_arrow),
                          onPressed: () {
                            // Use flutter_sound or just open with url_launcher
                            // openUrl(data['message']);
                          },
                        )
                        : Text(
                          data['message'],
                          style: TextStyle(
                            color: isCurrentUser ? Colors.white : Colors.black,
                          ),
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: MyTextfield(
                hintText: 'Type a message',
                obscureText: false,
                controller: messageController,
              ),
            ),
            GestureDetector(
              onLongPress: () async {
                setState(() => isRecording = true);
                await recorder.startRecorder(
                  toFile: 'voice.aac',
                  codec: Codec.aacMP4,
                );
              },
              onLongPressUp: () async {
                setState(() => isRecording = false);
                String? path = await recorder.stopRecorder();
                await sendVoiceMessage(File(path!));
              },
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isRecording ? Colors.green : Colors.black,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.mic, size: 16, color: Colors.white),
              ),
            ),
            const SizedBox(width: 6),
            IconButton(
              onPressed: sendTextMessage,
              icon: const Icon(
                Icons.arrow_upward,
                size: 16,
                color: Colors.white,
              ),
              style: const ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(Colors.black),
              ),
            ),
            const SizedBox(width: 10),
          ],
        ),
        const SizedBox(height: 30),
      ],
    );
  }

  void _showMessageOptions(BuildContext context, DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final messageId = doc.id;
    final isCurrentUser =
        data['senderId'] == FirebaseAuth.instance.currentUser!.uid;

    if (!isCurrentUser) return;

    showModalBottomSheet(
      context: context,
      builder:
          (context) => Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Edit'),
                onTap: () {
                  Navigator.pop(context);
                  _showEditDialog(context, doc);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete),
                title: const Text('Delete'),
                onTap: () {
                  Navigator.pop(context);
                  ChatService().deleteMessage(data['reciverId'], messageId);
                },
              ),
            ],
          ),
    );
  }

  void _showEditDialog(BuildContext context, DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final TextEditingController controller = TextEditingController(
      text: data['message'],
    );
    final messageId = doc.id;

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Edit Message'),
            content: TextField(
              controller: controller,
              decoration: const InputDecoration(hintText: 'Enter new message'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  ChatService().updateMessage(
                    data['reciverId'],
                    messageId,
                    controller.text.trim(),
                  );
                  Navigator.pop(context);
                },
                child: const Text('Update'),
              ),
            ],
          ),
    );
  }
}
