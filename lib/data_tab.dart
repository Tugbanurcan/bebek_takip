import 'package:flutter/material.dart';

class DataTab extends StatelessWidget {
  const DataTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Son Ölçümler", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              TextButton(onPressed: () {}, child: const Text("Tümünü Gör", style: TextStyle(color: Color(0xFFFF8A9E)))),
            ],
          ),
          const Text("Bebeğinizin en son kaydedilen sağlık verileri.", style: TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 20),

          // Ölçüm Kartları Izgarası (Grid)
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 15,
            crossAxisSpacing: 15,
            childAspectRatio: 1.2,
            children: [
              _buildMetricCard("Kilo", "8.2 kg", "Dün", Icons.scale, Colors.blue),
              _buildMetricCard("Boy", "68 cm", "1 hf önce", Icons.straighten, Colors.purple),
              _buildMetricCard("Baş Çevresi", "42 cm", "1 hf önce", Icons.face, Colors.orange),
              _buildMetricCard("Ateş", "36.5 °C", "Bugün", Icons.thermostat, Colors.red),
            ],
          ),

          const SizedBox(height: 30),
          const Text("Yaklaşan Kontroller", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),

          // Kontrol Kartı
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
            ),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.pink.shade50, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.calendar_today, color: Color(0xFFFF8A9E)),
              ),
              title: const Text("6 Ay Aşısı", style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text("Dr. Ayşe Yılmaz • 15 Kasım, 14:00"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            ),
          ),
          const SizedBox(height: 100), // Buton için boşluk
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, String time, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
              Text(time, style: const TextStyle(color: Colors.grey, fontSize: 10)),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          )
        ],
      ),
    );
  }
}