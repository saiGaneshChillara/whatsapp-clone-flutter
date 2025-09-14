class ChatContact {
  final String name;
  final String profilePicture;
  final String contactId;
  final DateTime timeSent;
  final String lastMessage;

  ChatContact({
    required this.contactId,
    required this.lastMessage,
    required this.name,
    required this.profilePicture,
    required this.timeSent,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'profilePicture': profilePicture,
      'contactId': contactId,
      'timeSent': timeSent.millisecondsSinceEpoch,
      'lastMessage': lastMessage,
    };
  }

  factory ChatContact.fromMap(Map<String, dynamic> map) {
    return ChatContact(
      contactId: map['contactId'] ?? "",
      lastMessage: map['lastMessage'] ?? "",
      name: map['name'] ?? "",
      profilePicture: map['profilePicture'] ?? "",
      timeSent: DateTime.fromMillisecondsSinceEpoch(map['timeSent']),
    );
  }
}


