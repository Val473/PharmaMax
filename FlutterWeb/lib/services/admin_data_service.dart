import 'api_service.dart';
import 'session_service.dart';

class AdminDataService {

  /// 🔥 admin connecté
  static Map<String, dynamic>? admin;

  /// 🔥 pharmacie connectée
  static Map<String, dynamic>? pharmacy;

  /// 🔥 profile admin
  static Map<String, dynamic>? profile;

  /// 🔥 settings admin
  static Map<String, dynamic>? settings;

  /// 🔥 admin id
  static int? adminId;

  /// ===================================================
  /// LOAD ALL DATA
  /// ===================================================

  static Future<bool> loadAdminData() async {

    try {

      /// 🔥 SESSION ADMIN
      adminId =
          await SessionService.getAdminId();

      if (adminId == null) {

        print("ADMIN NON CONNECTÉ");

        return false;
      }

      print("ADMIN ID => $adminId");

      /// ==========================================
      /// 🔥 PHARMACIE
      /// ==========================================

      final pharmacyRes =
          await ApiService.get(
        "pharmacies/my_pharmacy.php?admin_id=$adminId",
      );

      print(
        "PHARMACY RES => $pharmacyRes",
      );

      if (pharmacyRes["success"] == true) {

        pharmacy =
            pharmacyRes["pharmacy"];
      }

      /// ==========================================
      /// 🔥 PROFILE
      /// ==========================================

      final profileRes =
          await ApiService.get(
        "admin/get_admin_profile.php?admin_id=$adminId",
      );

      if (profileRes["success"] == true) {

        profile =
            profileRes["profile"];
      }

      /// ==========================================
      /// 🔥 SETTINGS
      /// ==========================================

      final settingsRes =
          await ApiService.get(
        "admin/get_admin_settings.php?admin_id=$adminId",
      );

      if (settingsRes["success"] == true) {

        settings =
            settingsRes["settings"];
      }

      return true;

    } catch (e) {

      print(
        "ADMIN DATA ERROR => $e",
      );

      return false;
    }
  }
}