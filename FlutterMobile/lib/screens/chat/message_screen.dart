import 'package:flutter/material.dart';
import '../../models/message.dart';
import '../../services/message_service.dart';
import '../../widgets/chat_bubble.dart';

class MessageScreen extends StatefulWidget {
  final int userId;
  final int pharmacienId;
  final int conversationId;

  MessageScreen({
    required this.userId,
    required this.pharmacienId,
    required this.conversationId,
  });

  @override
  _MessageScreenState createState() => _MessageScreenState();
}

class _MessageScreenState extends State<MessageScreen> {
  List<Message> messages = [];
  bool loading = true;
  TextEditingController messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchMessages();
  }

  Future<void> fetchMessages() async {
    try {
      final data = await MessageService.getMessages(widget.conversationId);
      setState(() {
        messages = data;
        loading = false;
      });
    } catch (e) {
      print('Erreur fetchMessages: $e');
      setState(() => loading = false);
    }
  }

  void sendMessage() async {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    final body = {
      'conversation_id': widget.conversationId,
      'expediteur_id': widget.userId,
      'message': text,
      'date_envoi': DateTime.now().toIso8601String(),
    };

    try {
      await MessageService.sendMessage(body);
      messageController.clear();
      await fetchMessages();
    } catch (e) {
      print('Erreur sendMessage: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chat avec Pharmacien ${widget.pharmacienId}'),
      ),
      body: Column(
        children: [
          Expanded(
            child: loading
                ? Center(child: CircularProgressIndicator())
                : messages.isEmpty
                    ? Center(child: Text('Aucun message'))
                    : ListView.builder(
                        reverse: true,
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final msg = messages[messages.length - 1 - index];
                          final isMe = msg.expediteurId == widget.userId;
                          return ChatBubble(
                            message: msg.message,
                            isMe: isMe,
                           // time: msg.dateEnvoi,
                          );
                        },
                      ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageController,
                    decoration: InputDecoration(
                      hintText: 'Écrire un message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16),
                    ),
                  ),
                ),
                SizedBox(width: 6),
                IconButton(
                  icon: Icon(Icons.send, color: Colors.blueAccent),
                  onPressed: sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}