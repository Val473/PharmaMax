import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {

  List notifications = [];
  bool loading = true;
  bool enabled = true;

  int userId = 1; // 🔥 à remplacer

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  // 📥 LOAD
  Future<void> loadNotifications() async {
    final res = await ApiService.get(
      'notification.php?user_id=$userId',
    );

    setState(() {
      notifications = res['notifications'] ?? [];
      loading = false;
    });
  }

  // ✔ MARQUER COMME LU
  Future<void> markAsRead(int id) async {
    await ApiService.put(
      'notification.php?id=$id',
      {"lu": 1},
    );

    loadNotifications();
  }

  // ❌ DELETE
  Future<void> deleteNotif(int id) async {
    await ApiService.delete(
      'notification.php?id=$id',
    );

    loadNotifications();
  }

  int get unreadCount =>
      notifications.where((n) => n['lu'] == 0).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Notifications (${unreadCount})"),
        backgroundColor: Colors.green,
      ),

      body: Column(
        children: [

          // 🔔 SWITCH ACTIVER / DESACTIVER
          SwitchListTile(
            title: const Text("Activer les notifications"),
            value: enabled,
            onChanged: (val) {
              setState(() => enabled = val);
            },
          ),

          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : notifications.isEmpty
                    ? const Center(child: Text("Aucune notification"))
                    : ListView.builder(
                        itemCount: notifications.length,
                        itemBuilder: (context, index) {

                          final n = notifications[index];

                          return Card(
                            color: n['lu'] == 0
                                ? Colors.green.withOpacity(0.1)
                                : Colors.white,

                            child: ListTile(
                              leading: Icon(
                                Icons.notifications,
                                color: n['lu'] == 0
                                    ? Colors.green
                                    : Colors.grey,
                              ),

                              title: Text(n['message'] ?? ""),

                              subtitle: Text(n['date_notification'] ?? ""),

                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [

                                  // ✔ LU
                                  if (n['lu'] == 0)
                                    IconButton(
                                      icon: const Icon(Icons.done),
                                      onPressed: () =>
                                          markAsRead(n['id']),
                                    ),

                                  // ❌ DELETE
                                  IconButton(
                                    icon: const Icon(Icons.delete),
                                    onPressed: () =>
                                        deleteNotif(n['id']),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          )
        ],
      ),
    );
  }
}