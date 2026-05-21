import 'package:flutter/material.dart';
import '../../services/dashboard/dashboard_statistics_service.dart';
import 'package:fl_chart/fl_chart.dart';

class AdminStatistiquesScreen extends StatefulWidget {
  const AdminStatistiquesScreen({super.key});

  @override
  State<AdminStatistiquesScreen> createState() =>
      _AdminStatistiquesScreenState();
}

class _AdminStatistiquesScreenState extends State<AdminStatistiquesScreen> {
  late Future<Map<String, dynamic>> futureStats;

  @override
  void initState() {
    super.initState();

    futureStats = DashboardStatisticsService.getStatistics();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: futureStats,

      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xff16A34A)),
          );
        }

        final data = snapshot.data!;

        final stats = data["stats"];

        final resume = data["resume"];

        final topProducts = data["top_products"];

        final evolution = data["evolution"];

        final repartition = data["repartition"];

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// HEADER
              const Text(
                "📊 Statistiques de la pharmacie",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              const Text(
                "Analyse des ventes, commandes, produits et performances.",
                style: TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 24),

              /// TOP KPI
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),

                crossAxisCount: 4,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.8,

                children: [
                  StatCard(
                    title: "Ventes du mois",

                    value: "${stats["sales"]} FCFA",

                    icon: Icons.payments,
                  ),

                  StatCard(
                    title: "Commandes",

                    value: stats["orders"].toString(),

                    icon: Icons.shopping_cart,
                  ),

                  StatCard(
                    title: "Clients",

                    value: stats["clients"].toString(),

                    icon: Icons.people,
                  ),

                  StatCard(
                    title: "Produits",

                    value: stats["products"].toString(),

                    icon: Icons.medication,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              /// BODY
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// LEFT
                  Expanded(
                    flex: 7,
                    child: Column(
                      children: [
                        /// CHART PLACEHOLDER
                        sectionCard(
                          title: "Évolution des ventes",
                          child: Container(
                            height: 320,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xffF8FAFC),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: SalesChart(evolution: evolution),
                          ),
                        ),

                        const SizedBox(height: 20),

                        sectionCard(
                          title: "Top produits vendus",
                          child: Column(
                            children: topProducts.map<Widget>((p) {
                              return ProductLine(
                                name: p["nom"],

                                qty: "${p["ventes"]} ventes",
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 20),

                  /// RIGHT
                  Expanded(
                    flex: 4,
                    child: Column(
                      children: [
                        sectionCard(
                          title: "Répartition",
                          child: Column(
                            children: [
                              ProgressLine(
                                title: "Commandes retirées",

                                percent: repartition["livrees"].toDouble(),
                              ),

                              const SizedBox(height: 18),

                              ProgressLine(
                                title: "Réservations",

                                percent: repartition["reservations"].toDouble(),
                              ),

                              const SizedBox(height: 18),

                              ProgressLine(
                                title: "Clients fidèles",

                                percent: repartition["fideles"].toDouble(),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        sectionCard(
                          title: "Résumé rapide",
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ResumeLine(
                                title: "Aujourd'hui",
                                value: "${resume["today"]} commandes",
                              ),

                              ResumeLine(
                                title: "Cette semaine",
                                value: "${resume["week"]} commandes",
                              ),

                              ResumeLine(
                                title: "Ce mois",
                                value: "${resume["month"]} commandes",
                              ),

                              ResumeLine(
                                title: "CA estimé",
                                value: "${stats["sales"]} FCFA",
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  /// SECTION CARD
  Widget sectionCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),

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

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 18),

          child,
        ],
      ),
    );
  }
}

/// ======================
/// TOP CARD
/// ======================
class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const StatCard({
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
            width: 54,
            height: 54,

            decoration: BoxDecoration(
              color: const Color(0xff16A34A).withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),

            child: Icon(icon, color: const Color(0xff16A34A)),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  title,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ======================
/// PRODUCT LINE
/// ======================
class ProductLine extends StatelessWidget {
  final String name;
  final String qty;

  const ProductLine({super.key, required this.name, required this.qty});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name),

          Text(
            qty,
            style: const TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// ======================
/// PROGRESS LINE
/// ======================
class ProgressLine extends StatelessWidget {
  final String title;
  final double percent;

  const ProgressLine({super.key, required this.title, required this.percent});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title),

        const SizedBox(height: 8),

        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: percent,
            minHeight: 10,
            backgroundColor: Colors.grey.shade200,
            color: const Color(0xff16A34A),
          ),
        ),
      ],
    );
  }
}

/// ======================
/// RESUME
/// ======================
class ResumeLine extends StatelessWidget {
  final String title;
  final String value;

  const ResumeLine({super.key, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title),

          Text(
            value,
            style: const TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class SalesChart extends StatelessWidget {
  final List<dynamic> evolution;

  const SalesChart({super.key, required this.evolution});

  @override
  Widget build(BuildContext context) {
    if (evolution.isEmpty) {
      return const Center(child: Text("Aucune donnée"));
    }

    return SizedBox(
      height: 300,

      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: true),

          borderData: FlBorderData(show: false),

          titlesData: FlTitlesData(
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),

            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),

            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,

                getTitlesWidget: (value, meta) {
                  int index = value.toInt();

                  if (index >= evolution.length) {
                    return const SizedBox();
                  }

                  return Padding(
                    padding: const EdgeInsets.only(top: 8),

                    child: Text(
                      evolution[index]["jour"],

                      style: const TextStyle(fontSize: 12),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
