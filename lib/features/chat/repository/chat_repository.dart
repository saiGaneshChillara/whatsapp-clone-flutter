import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:myapp/common/enums/message_enum.dart';
import 'package:myapp/common/utils/utils.dart';
import 'package:myapp/models/chat_contact.dart';
import 'package:myapp/models/message.dart';
import 'package:myapp/models/user_model.dart';
import 'package:riverpod/riverpod.dart';
import 'package:uuid/uuid.dart';

final chatRepositoryProvider = Provider(
  (ref) => ChatRepository(
    auth: FirebaseAuth.instance,
    firestore: FirebaseFirestore.instance,
  ),
);

class ChatRepository {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  ChatRepository({required this.auth, required this.firestore});

  void _saveDataToContactsCollection(
    UserModel senderUserData,
    UserModel reciverUserData,
    String text,
    DateTime timeSent,
    String reciverUserId,
  ) async {
    var reciverChatContact = ChatContact(
      name: senderUserData.name,
      profilePicture: senderUserData.profilePic,
      contactId: senderUserData.uid,
      timeSent: timeSent,
      lastMessage: text,
    );

    await firestore
        .collection('users')
        .doc(reciverUserId)
        .collection('chats')
        .doc(auth.currentUser!.uid)
        .set(reciverChatContact.toMap());

    var senderChatContact = ChatContact(
      name: reciverUserData.name,
      profilePicture: reciverUserData.profilePic,
      contactId: reciverUserData.uid,
      timeSent: timeSent,
      lastMessage: text,
    );

    await firestore
        .collection('users')
        .doc(auth.currentUser!.uid)
        .collection('chats')
        .doc(reciverUserId)
        .set(senderChatContact.toMap());
  }

  void _saveMessageToMessageCollection({
    required String reciverUserId,
    required String text,
    required DateTime timeSent,
    required String messageId,
    required String senderUsername,
    required String reciverUsername,
    required MessageEnum messageType,
  }) async {
    final message = Message(
      senderId: auth.currentUser!.uid,
      reciverId: reciverUserId,
      text: text,
      type: messageType,
      timeSent: timeSent,
      messageId: messageId,
      isSeen: false,
    );

    await firestore
        .collection('users')
        .doc(auth.currentUser!.uid)
        .collection('chats')
        .doc(reciverUserId)
        .collection('messages')
        .doc(messageId)
        .set(message.toMap());

    await firestore
        .collection('users')
        .doc(reciverUserId)
        .collection('chats')
        .doc(auth.currentUser!.uid)
        .collection('messages')
        .doc(messageId)
        .set(message.toMap());
  }

  Stream<List<ChatContact>> getChatContacts() {
    return firestore
        .collection('users')
        .doc(auth.currentUser!.uid)
        .collection('chats')
        .snapshots()
        .asyncMap((event) async {
          List<ChatContact> contacts = [];
          for (var document in event.docs) {
            var chatContact = ChatContact.fromMap(document.data());
            var userData = await firestore
                .collection('users')
                .doc(chatContact.contactId)
                .get();
            var user = UserModel.fromMap(userData.data()!);

            contacts.add(
              ChatContact(
                contactId: chatContact.contactId,
                lastMessage: chatContact.lastMessage,
                name: user.name,
                profilePicture: user.profilePic,
                timeSent: chatContact.timeSent,
              ),
            );
          }
          return contacts;
        });
  }

  void sendTextMessage({
    required BuildContext context,
    required String text,
    required String reciverUserId,
    required UserModel senderUser,
  }) async {
    try {
      var timeSent = DateTime.now();

      UserModel reciverUser;
      var userDataMap = await firestore
          .collection('users')
          .doc(reciverUserId)
          .get();
      reciverUser = UserModel.fromMap(userDataMap.data()!);

      var messageId = const Uuid().v1();

      _saveDataToContactsCollection(
        senderUser,
        reciverUser,
        text,
        timeSent,
        reciverUserId,
      );

      _saveMessageToMessageCollection(
        reciverUserId: reciverUserId,
        text: text,
        timeSent: timeSent,
        messageId: messageId,
        senderUsername: senderUser.name,
        reciverUsername: reciverUser.name,
        messageType: MessageEnum.text,
      );
    } catch (e) {
      showSnackBar(context: context, content: e.toString());
    }
  }

  Stream<List<Message>> getChatStream(String reciverUserId) {
    return firestore
        .collection('users')
        .doc(auth.currentUser!.uid)
        .collection('chats')
        .doc(reciverUserId)
        .collection('messages')
        .orderBy('timeSent')
        .snapshots()
        .map((event) {
          List<Message> messages = [];
          for (var document in event.docs) {
            messages.add(Message.fromMap(document.data()));
          }
          return messages;
        });
  }
}
