import 'package:flutter/material.dart';

void main() => runApp(const GymApp());

class GymApp extends StatelessWidget {
  const GymApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gym Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFFFF5722),
        brightness: Brightness.dark,
      ),
      home: const HomeShell(),
    );
  }
}

// ---------- Demo data ----------
class Member {
  final String name, plan, status;
  final int daysLeft;
  const Member(this.name, this.plan, this.status, this.daysLeft);
}

const members = <Member>[
  Member('Rahul Patil', 'Annual', 'Active', 210),
  Member('Sneha Joshi', 'Quarterly', 'Active', 45),
  Member('Amit Deshmukh', 'Monthly', 'Expiring', 3),
  Member('Priya Kulkarni', 'Annual', 'Active', 142),
  Member('Vikas More', 'Monthly', 'Expired', 0),
  Member('Neha Shinde', 'Quarterly', 'Active', 60),
  Member('Rohan Gaikwad', 'Monthly', 'Expiring', 5),
];

const weeklyCheckins = <String, int>{
  'Mon': 82, 'Tue': 74, 'Wed': 91, 'Thu': 68, 'Fri': 96, 'Sat': 110, 'Sun': 45,
};

const classes = <(String, String, String, int, int)>[
  ('Morning HIIT', '06:00 AM', 'Coach Arjun', 18, 20),
  ('Yoga Flow', '08:00 AM', 'Coach Meera', 12, 15),
  ('Strength 101', '05:30 PM', 'Coach Sameer', 20, 20),
  ('Zumba', '07:00 PM', 'Coach Pooja', 9, 25),
];

Color statusColor(String s) => switch (s) {
      'Active' => Colors.greenAccent,
      'Expiring' => Colors.amber,
      _ => Colors.redAccent,
    };

// ---------- Shell ----------
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;
  final pages = const [DashboardPage(), MembersPage(), ClassesPage()];
  final titles = const ['Dashboard', 'Members', 'Classes'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[index],
            style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: CircleAvatar(child: Icon(Icons.fitness_center)),
          ),
        ],
      ),
      body: pages[index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Dashboard'),
          NavigationDestination(
              icon: Icon(Icons.people_outline),
              selectedIcon: Icon(Icons.people),
              label: 'Members'),
          NavigationDestination(
              icon: Icon(Icons.event_outlined),
              selectedIcon: Icon(Icons.event),
              label: 'Classes'),
        ],
      ),
    );
  }
}

// ---------- Dashboard ----------
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: const [
            StatCard('Active Members', '248', Icons.groups, Colors.greenAccent),
            StatCard('Today Check-ins', '86', Icons.login, Colors.lightBlueAccent),
            StatCard('Revenue (Month)', '₹1.9L', Icons.currency_rupee, Colors.amber),
            StatCard('Expiring Soon', '12', Icons.warning_amber, Colors.redAccent),
          ],
        ),
        const SizedBox(height: 20),
        const Text('Weekly Check-ins',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              height: 180,
              child: CustomPaint(
                size: Size.infinite,
                painter: BarChartPainter(
                  weeklyCheckins,
                  Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text('Expiring Memberships',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        ...members.where((m) => m.status != 'Active').map(
              (m) => Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text(m.name[0])),
                  title: Text(m.name),
                  subtitle: Text('${m.plan} plan'),
                  trailing: Text(
                    m.daysLeft == 0 ? 'Expired' : '${m.daysLeft}d left',
                    style: TextStyle(color: statusColor(m.status)),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

class StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const StatCard(this.label, this.value, this.icon, this.color, {super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color),
            Text(value,
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}

class BarChartPainter extends CustomPainter {
  final Map<String, int> data;
  final Color color;
  BarChartPainter(this.data, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final maxV = data.values.reduce((a, b) => a > b ? a : b).toDouble();
    final slot = size.width / data.length;
    final barW = slot * 0.5;
    final chartH = size.height - 22;
    final paint = Paint()..color = color;
    var i = 0;
    data.forEach((label, v) {
      final h = chartH * v / maxV;
      final x = i * slot + (slot - barW) / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(x, chartH - h, barW, h), const Radius.circular(6)),
        paint,
      );
      final tp = TextPainter(
        text: TextSpan(
            text: label,
            style: const TextStyle(color: Colors.white70, fontSize: 11)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x + (barW - tp.width) / 2, chartH + 6));
      i++;
    });
  }

  @override
  bool shouldRepaint(covariant BarChartPainter old) => old.data != data;
}

// ---------- Members ----------
class MembersPage extends StatefulWidget {
  const MembersPage({super.key});
  @override
  State<MembersPage> createState() => _MembersPageState();
}

class _MembersPageState extends State<MembersPage> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final list = members
        .where((m) => m.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SearchBar(
            hintText: 'Search members',
            leading: const Icon(Icons.search),
            onChanged: (v) => setState(() => query = v),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: list.length,
            itemBuilder: (_, i) {
              final m = list[i];
              return ListTile(
                leading: CircleAvatar(child: Text(m.name[0])),
                title: Text(m.name),
                subtitle: Text('${m.plan} • ${m.daysLeft} days left'),
                trailing: Chip(
                  label: Text(m.status),
                  side: BorderSide(color: statusColor(m.status)),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ---------- Classes ----------
class ClassesPage extends StatelessWidget {
  const ClassesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final c in classes)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(c.$1,
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w600)),
                      Text(c.$2),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(c.$3, style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: c.$4 / c.$5,
                    borderRadius: BorderRadius.circular(8),
                    minHeight: 8,
                  ),
                  const SizedBox(height: 6),
                  Text(c.$4 == c.$5
                      ? 'Full (${c.$4}/${c.$5})'
                      : '${c.$4}/${c.$5} booked'),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
