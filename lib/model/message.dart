class MessageModel {
  final String senderId;
  final String senderMail;
  final String receiverId;
  final String message;
  final String timeStamp;

  MessageModel({
    required this.senderId,
    required this.senderMail,
    required this.receiverId,
    required this.message,
    required this.timeStamp
  });

  Map<String,dynamic> toMap(){
    return {
      'senderId':senderId,
      'senderMail':senderMail,
      'receiverId':receiverId,
      'message':message,
      'timeStamp':timeStamp
    };
  }
}