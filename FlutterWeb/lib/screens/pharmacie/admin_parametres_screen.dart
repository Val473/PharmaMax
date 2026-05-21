import 'package:flutter/material.dart';
import '../../services/dashboard/dashboard_profile_service.dart';
import '../../services/dashboard/dashboard_settings_service.dart';

class AdminParametresScreen extends StatefulWidget {
  const AdminParametresScreen({super.key});

  @override
  State<AdminParametresScreen> createState() =>
      _AdminParametresScreenState();
}

class _AdminParametresScreenState
    extends State<AdminParametresScreen> {

  /// ADMIN ID
  final int adminId = 1;

  bool loading = true;

  bool saving = false;

  /// PROFILE
  String nom = "";
  String email = "";
  String telephone = "";

  /// SETTINGS
  bool notifCommande = true;
  bool notifStock = true;
  bool notifClients = false;
  bool modeSombre = false;
  bool doubleAuth = false;

  @override
  void initState() {
    super.initState();

    loadData();
  }

  Future<void> loadData() async {

    try {

      /// PROFILE
      final profile =
          await DashboardProfileService
              .getProfile(adminId);

      if (profile["success"] == true) {

        final p =
            profile["profile"];

        nom =
            p["nom"] ?? "";

        email =
            p["email"] ?? "";

        telephone =
            p["telephone"] ?? "";
      }

      /// SETTINGS
      final settings =
          await DashboardSettingsService
              .getSettings(adminId);

      if (settings["success"] == true) {

        final s =
            settings["settings"];

        notifCommande =
            s["notif_commande"] == 1;

        notifStock =
            s["notif_stock"] == 1;

        notifClients =
            s["notif_clients"] == 1;

        modeSombre =
            s["mode_sombre"] == 1;

        doubleAuth =
            s["double_auth"] == 1;
      }

    } catch (e) {

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(

        SnackBar(
          backgroundColor:
              Colors.red,
          content: Text(
            e.toString(),
          ),
        ),
      );
    }

    setState(() {
      loading = false;
    });
  }

  Future<void> saveSettings() async {

    setState(() {
      saving = true;
    });

    final res =
        await DashboardSettingsService
            .saveSettings(

      adminId: adminId,

      notifCommande:
          notifCommande,

      notifStock:
          notifStock,

      notifClients:
          notifClients,

      modeSombre:
          modeSombre,

      doubleAuth:
          doubleAuth,
    );

    setState(() {
      saving = false;
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(

      SnackBar(

        backgroundColor:
            res["success"] == true
            ? Colors.green
            : Colors.red,

        content: Text(
          res["message"],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    if (loading) {

      return const Center(

        child:
            CircularProgressIndicator(
          color: Color(0xff16A34A),
        ),
      );
    }

    return SingleChildScrollView(

      child: Column(

        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          /// HEADER
          const Text(

            "⚙️ Paramètres",

            style: TextStyle(
              fontSize: 28,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 24),

          /// PROFIL
          sectionTitle(
            "Profil administrateur",
          ),

          settingsCard(

            child: Column(
              children: [

                profileRow(
                  Icons.person,
                  "Nom",
                  nom,
                ),

                divider(),

                profileRow(
                  Icons.email,
                  "Email",
                  email,
                ),

                divider(),

                profileRow(
                  Icons.phone,
                  "Téléphone",
                  telephone,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          /// NOTIFICATIONS
          sectionTitle(
            "Notifications",
          ),

          settingsCard(

            child: Column(
              children: [

                switchTile(

                  "Nouvelle commande",

                  "Recevoir une alerte à chaque réservation",

                  notifCommande,

                  (v) => setState(
                    () =>
                        notifCommande =
                            v,
                  ),
                ),

                divider(),

                switchTile(

                  "Stock faible",

                  "Être averti quand le stock baisse",

                  notifStock,

                  (v) => setState(
                    () =>
                        notifStock =
                            v,
                  ),
                ),

                divider(),

                switchTile(

                  "Nouveaux clients",

                  "Alerte lorsqu’un client s’inscrit",

                  notifClients,

                  (v) => setState(
                    () =>
                        notifClients =
                            v,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          /// SECURITE
          sectionTitle(
            "Sécurité",
          ),

          settingsCard(

            child: Column(
              children: [

                switchTile(

                  "Double authentification",

                  "Sécuriser la connexion admin",

                  doubleAuth,

                  (v) => setState(
                    () =>
                        doubleAuth =
                            v,
                  ),
                ),

                divider(),

                ListTile(

                  leading:
                      const Icon(
                    Icons.lock_reset,
                    color:
                        Colors.orange,
                  ),

                  title: const Text(
                    "Changer mot de passe",
                  ),

                  subtitle:
                      const Text(
                    "Mettre à jour votre mot de passe",
                  ),

                  trailing:
                      const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                  ),

                  onTap: () {},
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          /// APPARENCE
          sectionTitle(
            "Apparence",
          ),

          settingsCard(

            child: switchTile(

              "Mode sombre",

              "Activer thème sombre",

              modeSombre,

              (v) => setState(
                () =>
                    modeSombre =
                        v,
              ),
            ),
          ),

          const SizedBox(height: 24),

          /// ACTIONS
          Row(
            children: [

              Expanded(

                child:
                    ElevatedButton.icon(

                  onPressed:
                      saving
                          ? null
                          : saveSettings,

                  icon:
                      saving
                          ? const SizedBox(

                              height: 18,

                              width: 18,

                              child:
                                  CircularProgressIndicator(

                                strokeWidth:
                                    2,

                                color:
                                    Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.save,
                            ),

                  label: Text(

                    saving
                        ? "Enregistrement..."
                        : "Enregistrer",
                  ),

                  style:
                      ElevatedButton
                          .styleFrom(

                    backgroundColor:
                        const Color(
                      0xff16A34A,
                    ),

                    foregroundColor:
                        Colors.white,

                    padding:
                        const EdgeInsets
                            .symmetric(
                      vertical: 18,
                    ),

                    shape:
                        RoundedRectangleBorder(

                      borderRadius:
                          BorderRadius
                              .circular(
                        14,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 16),

              Expanded(

                child:
                    OutlinedButton.icon(

                  onPressed: () {},

                  icon: const Icon(
                    Icons.logout,
                    color: Colors.red,
                  ),

                  label: const Text(

                    "Déconnexion",

                    style: TextStyle(
                      color:
                          Colors.red,
                    ),
                  ),

                  style:
                      OutlinedButton
                          .styleFrom(

                    padding:
                        const EdgeInsets
                            .symmetric(
                      vertical: 18,
                    ),

                    side:
                        const BorderSide(
                      color:
                          Colors.red,
                    ),

                    shape:
                        RoundedRectangleBorder(

                      borderRadius:
                          BorderRadius
                              .circular(
                        14,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  /// SECTION TITLE
  Widget sectionTitle(
    String title,
  ) {

    return Padding(

      padding:
          const EdgeInsets.only(
        bottom: 12,
      ),

      child: Text(

        title,

        style: const TextStyle(

          fontSize: 18,

          fontWeight:
              FontWeight.bold,
        ),
      ),
    );
  }

  /// CARD
  Widget settingsCard({
    required Widget child,
  }) {

    return Container(

      width: double.infinity,

      padding:
          const EdgeInsets.all(
        18,
      ),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius:
            BorderRadius.circular(
          18,
        ),

        boxShadow: [

          BoxShadow(

            color: Colors.black
                .withOpacity(
              0.04,
            ),

            blurRadius: 10,

            offset:
                const Offset(
              0,
              5,
            ),
          ),
        ],
      ),

      child: child,
    );
  }

  /// DIVIDER
  Widget divider() {

    return const Divider(
      height: 1,
    );
  }

  /// PROFILE ROW
  Widget profileRow(
    IconData icon,
    String label,
    String value,
  ) {

    return ListTile(

      leading: Icon(
        icon,
        color:
            const Color(
          0xff16A34A,
        ),
      ),

      title: Text(label),

      subtitle: Text(value),
    );
  }

  /// SWITCH
  Widget switchTile(

    String title,

    String subtitle,

    bool value,

    Function(bool) onChanged,
  ) {

    return SwitchListTile(

      value: value,

      onChanged: onChanged,

      activeColor:
          const Color(
        0xff16A34A,
      ),

      title: Text(title),

      subtitle: Text(subtitle),

      contentPadding:
          EdgeInsets.zero,
    );
  }
}