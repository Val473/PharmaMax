import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class SessionGuard extends StatefulWidget {
  final Widget child;

  const SessionGuard({super.key, required this.child});

  @override
  State<SessionGuard> createState() => _SessionGuardState();
}

class _SessionGuardState extends State<SessionGuard> {
  bool loading = true;
  bool allowed = false;

  @override
  void initState() {
    super.initState();
    checkSession();
  }

  Future<void> checkSession() async {
    try {
      // 🔥 plus tard: token storage (SharedPreferences)
      final res = await ApiService.get("admin/session.php");

      setState(() {
        allowed = res["success"] == true;
        loading = false;
      });
    } catch (e) {
      setState(() {
        allowed = false;
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (!allowed) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Session expirée"),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, "/login");
                },
                child: const Text("Se reconnecter"),
              )
            ],
          ),
        ),
      );
    }

    return widget.child;
  }
}