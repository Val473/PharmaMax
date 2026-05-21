import 'package:flutter/material.dart';
import '../../models/conversation.dart';
import '../../services/conversation_service.dart';
import 'message_screen.dart';

class ConversationScreen extends StatefulWidget {
  final int userId;

  ConversationScreen({required this.userId});

  @override
  _ConversationScreenState createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  List<Conversation> conversations = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchConversations();
  }

  void fetchConversations() async {
    try {
      final data = await ConversationService.getUserConversations(widget.userId);
      setState(() {
        conversations = data;
        loading = false;
      });
    } catch (e) {
      print('Erreur fetchConversations: $e');
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Conversations')),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : conversations.isEmpty
              ? Center(child: Text('Aucune conversation'))
              : ListView.builder(
                  itemCount: conversations.length,
                  itemBuilder: (context, index) {
                    final conv = conversations[index];
                    return ListTile(
                      leading: CircleAvatar(child: Icon(Icons.local_pharmacy)),
                      title: Text('Pharmacien ID: ${conv.pharmacienId}'),
                      subtitle: Text('Conversation depuis: ${conv.dateCreated.toLocal().toString().split(' ')[0]}'),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MessageScreen(
                              userId: widget.userId,
                              pharmacienId: conv.pharmacienId,
                              conversationId: conv.id,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}