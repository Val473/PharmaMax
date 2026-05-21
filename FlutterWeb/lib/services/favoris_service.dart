class FavorisService {
  static Set<int> favoris = {};

  static void toggle(int id) {
    if (favoris.contains(id)) {
      favoris.remove(id);
    } else {
      favoris.add(id);
    }
  }

  static bool isFavori(int id) {
    return favoris.contains(id);
  }

  static List<int> getAll() {
    return favoris.toList();
  }
}