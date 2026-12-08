import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:minimal_chat_app/services/chat_service.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key, required this.userMail, required this.receiverID});
  final String userMail;
  final String receiverID;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController messageController = TextEditingController();
  final ChatService _chatService = ChatService();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  @override
  Widget build(BuildContext context) {
    final senderID = _auth.currentUser!.uid;
    return Scaffold(
      appBar: AppBar(title: Text(widget.userMail), centerTitle: true),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 18),
        child: Column(
          children: [
            StreamBuilder(
              stream: _chatService.getAllMessage(
                senderID: senderID,
                receiverID: widget.receiverID,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return CircularProgressIndicator();
                }
                if (snapshot.hasError) {
                  return Center(child: Text(snapshot.error.toString()));
                }

                final data = snapshot.data!.docs;
                return Expanded(
                  child: ListView.builder(
                    itemCount: data.length,
                    itemBuilder: (context, index) {
                      final message = data[index]['message'];
                      final isCurrentUser =
                          _auth.currentUser!.uid == data[index]['senderId'];
                      var alignment = isCurrentUser
                          ? Alignment.centerLeft
                          : Alignment.centerRight;
                      return Align(
                        alignment: alignment,
                        child: Container(
                          padding: EdgeInsets.all(10),
                          margin: EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: isCurrentUser
                                ? Colors.grey.shade300
                                : Colors.green,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(message),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            MessageSendWidget(
              messageController: messageController,
              chatService: _chatService,
              widget: widget,
            ),
          ],
        ),
      ),
    );
  }
}

class MessageSendWidget extends StatelessWidget {
  const new({
    super.key,
    required this.messageController,
    required this._chatService,
    required this.widget,
  });

  final TextEditingController messageController;
  final ChatService _chatService;
  final ChatPage widget;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20),
      child: Row(
        spacing: 10,
        children: [
          Expanded(
            child: TextField(
              controller: messageController,
              decoration: InputDecoration(
                hintText: "Type a message",
                border: OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(),
                enabledBorder: OutlineInputBorder(),
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              if (messageController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Please type a message")),
                );
              } else {
                _chatService.sendMessage(
                  receiverId: widget.receiverID,
                  sendingMessage: messageController.text.trim(),
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Message send successfully")),
                );
              }
            },
            child: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.green,
              ),
              child: Icon(
                Icons.arrow_upward_rounded,
                size: 25,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
