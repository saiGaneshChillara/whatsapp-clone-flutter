import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myapp/features/auth/controller/auth_controller.dart';
import 'package:myapp/features/chat/repository/chat_repository.dart';
import 'package:myapp/models/chat_contact.dart';
import 'package:myapp/models/message.dart';

final chatControllerProvider = Provider((ref) {
  final chatRepository = ref.watch(chatRepositoryProvider);
  return ChatController(chatRepository: chatRepository, ref: ref);
});

class ChatController {
  final ChatRepository chatRepository;

  final ProviderRef ref;

  ChatController({required this.chatRepository, required this.ref});

  void sendTextMessage(
    BuildContext context,
    String text,
    String reciverUserId,
  ) {
    ref
        .read(userDataAuthProvider)
        .whenData(
          (val) => chatRepository.sendTextMessage(
            context: context,
            text: text,
            reciverUserId: reciverUserId,
            senderUser: val!,
          ),
        );
  }

  Stream<List<ChatContact>> getChatContacts() {
    return chatRepository.getChatContacts();
  }

  Stream<List<Message>> chatStream(String reciverUserId) {
    return chatRepository.getChatStream(reciverUserId);
  }
}
