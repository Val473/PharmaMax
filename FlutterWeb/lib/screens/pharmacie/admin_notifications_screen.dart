import 'package:flutter/material.dart';
import '../../services/dashboard/dashboard_notifications_service.dart';

class AdminNotificationsScreen extends StatefulWidget {
  const AdminNotificationsScreen({super.key});

  @override
  State<AdminNotificationsScreen> createState() =>
      _AdminNotificationsScreenState();
}

class _AdminNotificationsScreenState extends State<AdminNotificationsScreen> {
  bool loading = true;

  List notifications = [];
  Map stats = {};

  String filter = "all"; 
  
  List get filteredNotifications {
  if (filter == "unread") {
    return notifications.where((n) => n["is_read"] == 0).toList();
  }

  if (filter == "alert") {
    return notifications.where((n) => n["type"] == "alert").toList();
  }

  return notifications;
}
  
  

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() => loading = true);

    final data = await DashboardNotificationsService.getNotifications();

    notifications = data["notifications"];
    stats = data["stats"];

    setState(() => loading = false);
  }

  Future<void> markRead(int id) async {
  await DashboardNotificationsService.markAsRead(id);
  await load();
}


Future<void> clearAll() async {
  await DashboardNotificationsService.clearAll();
  await load();
}




  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// HEADER
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "🔔 Notifications",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),

            Row(
              children: [
                TextButton.icon(
                  onPressed: () async {
                    for (var n in notifications) {
                      await DashboardNotificationsService.markAsRead(n["id"]);
                    }
                    load();
                  },
                  icon: const Icon(Icons.done_all, color: Color(0xff16A34A)),
                  label: const Text("Tout lire"),
                ),

                const SizedBox(width: 10),

                ElevatedButton.icon(
                  onPressed: clearAll,
                  icon: const Icon(Icons.delete),
                  label: const Text("Vider"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 22),

        /// STATS
        Row(
  children: [

    ChoiceChip(
      label: const Text("Tout"),
      selected: filter == "all",
      onSelected: (_) => setState(() => filter = "all"),
    ),

    const SizedBox(width: 10),

    ChoiceChip(
      label: Text("Non lues (${stats["unread"] ?? 0})"),
      selected: filter == "unread",
      onSelected: (_) => setState(() => filter = "unread"),
    ),

    const SizedBox(width: 10),

    ChoiceChip(
      label: Text("Alertes (${stats["alerts"] ?? 0})"),
      selected: filter == "alert",
      onSelected: (_) => setState(() => filter = "alert"),
    ),
  ],
),

        const SizedBox(height: 22),

        /// LISTE
        Expanded(
  child: loading
      ? const Center(child: CircularProgressIndicator())
      : ListView.builder(
          itemCount: filteredNotifications.length,
          itemBuilder: (context, index) {

            final n = filteredNotifications[index];

            Color color;

            switch (n["type"]) {
              case "order":
                color = Colors.blue;
                break;
              case "alert":
                color = Colors.orange;
                break;
              case "user":
                color = Colors.green;
                break;
              default:
                color = Colors.grey;
            }

            return GestureDetector(
              onTap: () => markRead(n["id"]),

              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),

                decoration: BoxDecoration(
                  color: n["is_read"] == 0
                      ? Colors.green.withOpacity(0.05)
                      : Colors.white,

                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xffEEEEEE)),
                ),

                child: Row(
                  children: [

                    Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.notifications, color: color),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Text(
                            n["title"],
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: n["is_read"] == 0
                                  ? Colors.black
                                  : Colors.grey,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            n["message"],
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [

                        Text(
                          n["created_at"],
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),

                        if (n["is_read"] == 0)
                          Container(
                            margin: const EdgeInsets.only(top: 6),
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
),
      ],
    );
  }
}

/// ======================
/// TOP BOX
/// ======================
class TopBox extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const TopBox({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,

            decoration: BoxDecoration(
              color: const Color(0xff16A34A).withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),

            child: Icon(icon, color: const Color(0xff16A34A)),
          ),

          const SizedBox(width: 14),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(title, style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }
}

/// ======================
/// TILE
/// ======================
class NotificationTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String time;
  final bool unread;

  const NotificationTile({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.time,
    this.unread = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),

      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xffEEEEEE))),
      ),

      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,

            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),

            child: Icon(icon, color: color),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),

                    if (unread)
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 5),

                Text(subtitle, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),

          const SizedBox(width: 14),

          Text(time, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }
}
