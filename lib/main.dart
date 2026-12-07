import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseDatabase.instance.databaseURL =
  'https://solarproject-674b8-default-rtdb.firebaseio.com/';

  await FirebaseAuth.instance.signInAnonymously();

  runApp(const SmartSolarPowerStationApp());
}

class SmartSolarPowerStationApp extends StatelessWidget {
  const SmartSolarPowerStationApp({super.key});




  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Portable IoT-Based Solar Emergency Power Station',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.orange,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  final List<Widget> pages = const [
    HomePage(),
    StatisticsPage(),
    BatteryPage(),
    SettingsPage(),
    ControlPage(),
  ];

  final List<String> pageTitles = [
    'Home',
    'Statistics',
    'Battery',
    'Settings',
    'Load Control',
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(pageTitles[selectedIndex]),
        centerTitle: true,
      ),

      body: pages[selectedIndex],

      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Statistics',
          ),
          NavigationDestination(
            icon: Icon(Icons.battery_0_bar_outlined),
            selectedIcon: Icon(Icons.battery_full),
            label: 'Battery',
          ),

          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
          NavigationDestination(
            icon: Icon(Icons.power_settings_new),
            label: 'Control',
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// HOME PAGE
// --------------------------------------------------
Future<void> testFirebaseConnection() async {
  final databaseRef = FirebaseDatabase.instance.ref('connection_test');

  await databaseRef.set({
    'status': 'connected',
    'message': 'Flutter app connected successfully',
    'timestamp': ServerValue.timestamp,
  });
}
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome section
          const Text(
            'Smart Solar Station',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Real-time energy monitoring',
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade600,
            ),
          ),

          const SizedBox(height: 20),

          // Battery Card
          _buildBatteryCard(),

          const SizedBox(height: 16),

          // Solar and Temperature cards
          Row(
            children: [
              Expanded(
                child: _buildInfoCard(
                  icon: Icons.wb_sunny,
                  title: 'Solar Power',
                  value: '32.7 W',
                  subtitle: 'Generating',
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: _buildInfoCard(
                  icon: Icons.thermostat,
                  title: 'Temperature',
                  value: '31 °C',
                  subtitle: 'Normal',
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Load Card
          _buildLoadCard(),

          const SizedBox(height: 16),

          // Connectivity Card
          _buildConnectivityCard(),

          const SizedBox(height: 20),

          Center(
            child: ElevatedButton(
              onPressed: () async {
                try {
                  await testFirebaseConnection();

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Firebase write successful!'),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Firebase error: $e'),
                      ),
                    );
                  }
                }
              },
              child: const Text('Test Firebase Connection'),
            ),
          ),

          const SizedBox(height: 16),

          // Last updated
          Center(
            child: Text(
              'Last updated: Just now',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // BATTERY CARD
  // --------------------------------------------------

  Widget _buildBatteryCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: Colors.green.withValues(alpha:0.12),
                  ),
                  child: const Icon(
                    Icons.battery_full,
                    size: 30,
                    color: Colors.green,
                  ),
                ),

                const SizedBox(width: 14),

                const Expanded(
                  child: Text(
                    'Battery',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const Text(
                  '82%',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Battery progress
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: const LinearProgressIndicator(
                value: 0.82,
                minHeight: 10,
                backgroundColor: Color(0xFFE0E0E0),
                color: Colors.green,
              ),
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _batteryDetail(
                  'Voltage',
                  '12.6 V',
                ),
                _batteryDetail(
                  'Current',
                  '2.4 A',
                ),
                _batteryDetail(
                  'Power',
                  '30.2 W',
                ),
              ],
            ),

            const SizedBox(height: 16),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                vertical: 10,
                horizontal: 14,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.green.withValues(alpha: 0.10),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bolt,
                    color: Colors.green,
                    size: 20,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Charging',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _batteryDetail(String title, String value) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // SOLAR / TEMPERATURE CARD
  // --------------------------------------------------

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              size: 32,
            ),

            const SizedBox(height: 14),

            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              value,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // LOAD CARD
  // --------------------------------------------------

  Widget _buildLoadCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color:Colors.orange.withValues(alpha: 0.12)
              ),
              child: const Icon(
                Icons.power,
                size: 30,
                color: Colors.orange,
              ),
            ),

            const SizedBox(width: 14),

            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Emergency Load',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Power consumption: 15.5 W',
                    style: TextStyle(
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.green.withValues(alpha:0.12),
              ),
              child: const Text(
                'ON',
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // CONNECTIVITY CARD
  // --------------------------------------------------

  Widget _buildConnectivityCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: Colors.blue.withValues(alpha: 0.12),
              ),
              child: const Icon(
                Icons.wifi,
                size: 30,
                color: Colors.blue,
              ),
            ),

            const SizedBox(width: 14),

            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ESP32 Connection',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Wi-Fi connection is active',
                    style: TextStyle(
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// STATISTICS PAGE
// --------------------------------------------------

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  int selectedPeriod = 0;

  final List<String> periods = [
    'Today',
    'Week',
    'Month',
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Energy Statistics',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Monitor solar generation and energy usage',
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade600,
            ),
          ),

          const SizedBox(height: 20),

          // Period selector
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: List.generate(
                periods.length,
                    (index) {
                  final isSelected = selectedPeriod == index;

                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedPeriod = index;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Theme.of(context)
                              .colorScheme
                              .primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Text(
                          periods[index],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.white
                                : Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 22),

          // Summary cards
          Row(
            children: [
              Expanded(
                child: _summaryCard(
                  icon: Icons.wb_sunny,
                  title: 'Solar Generated',
                  value: '4.2 kWh',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _summaryCard(
                  icon: Icons.power,
                  title: 'Energy Used',
                  value: '2.8 kWh',
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _summaryCard(
                  icon: Icons.battery_full,
                  title: 'Battery',
                  value: '82%',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _summaryCard(
                  icon: Icons.bolt,
                  title: 'Solar Power',
                  value: '32.7 W',
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Solar Power chart
          const Text(
            'Solar Power',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          _buildChartCard(),

          const SizedBox(height: 24),

          // Energy information
          const Text(
            'Energy Overview',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          _informationTile(
            Icons.wb_sunny,
            'Solar Energy Generated',
            '4.2 kWh',
          ),

          _informationTile(
            Icons.power,
            'Energy Consumed',
            '2.8 kWh',
          ),

          _informationTile(
            Icons.battery_full,
            'Average Battery Level',
            '78%',
          ),

          _informationTile(
            Icons.bolt,
            'Peak Solar Power',
            '45.6 W',
          ),

          const SizedBox(height: 20),

          Center(
            child: Text(
              'Statistics currently use sample data',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // SUMMARY CARD
  // --------------------------------------------------

  Widget _summaryCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              size: 30,
            ),

            const SizedBox(height: 12),

            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              value,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // SIMPLE CHART
  // --------------------------------------------------

  Widget _buildChartCard() {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            SizedBox(
              height: 190,
              child: CustomPaint(
                painter: SolarChartPainter(),
                child: Container(),
              ),
            ),

            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: const [
                Text('6 AM'),
                Text('9 AM'),
                Text('12 PM'),
                Text('3 PM'),
                Text('6 PM'),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(width: 6),
                const Text('Solar Power'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // INFORMATION TILE
  // --------------------------------------------------

  Widget _informationTile(
      IconData icon,
      String title,
      String value,
      ) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          size: 28,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------
// SIMPLE SOLAR CHART PAINTER
// --------------------------------------------------

class SolarChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final axisPaint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1;

    final linePaint = Paint()
      ..color = Colors.orange
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Horizontal grid lines
    for (int i = 1; i <= 4; i++) {
      final y = size.height * i / 5;

      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        axisPaint,
      );
    }

    // Vertical axis
    canvas.drawLine(
      const Offset(0, 0),
      Offset(0, size.height),
      axisPaint,
    );

    // Sample data points
    final points = [
      Offset(size.width * 0.00, size.height * 0.88),
      Offset(size.width * 0.20, size.height * 0.55),
      Offset(size.width * 0.40, size.height * 0.20),
      Offset(size.width * 0.60, size.height * 0.35),
      Offset(size.width * 0.80, size.height * 0.62),
      Offset(size.width * 1.00, size.height * 0.88),
    ];

    final path = Path();

    path.moveTo(
      points[0].dx,
      points[0].dy,
    );

    for (int i = 1; i < points.length; i++) {
      path.lineTo(
        points[i].dx,
        points[i].dy,
      );
    }

    canvas.drawPath(path, linePaint);

    // Data point circles
    final pointPaint = Paint()
      ..color = Colors.orange
      ..style = PaintingStyle.fill;

    for (final point in points) {
      canvas.drawCircle(
        point,
        5,
        pointPaint,
      );
    }
  }

  @override
  bool shouldRepaint(
      covariant CustomPainter oldDelegate,
      ) {
    return false;
  }
}
class ControlPage extends StatefulWidget {
  const ControlPage({super.key});

  @override
  State<ControlPage> createState() => _ControlPageState();
}

class _ControlPageState extends State<ControlPage> {
  bool isLoadOn = true;
  bool automaticMode = true;
  bool isTorchOn = false;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Load Control',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Manage your emergency power output',
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade600,
            ),
          ),

          const SizedBox(height: 20),

          // Emergency Load Card
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(
                    Icons.power_settings_new,
                    size: 55,
                    color: isLoadOn ? Colors.green : Colors.grey,
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Emergency Load',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    isLoadOn ? 'ON' : 'OFF',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: isLoadOn ? Colors.green : Colors.red,
                    ),
                  ),

                  const SizedBox(height: 12),

                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Load Power'),
                    subtitle: Text(
                      isLoadOn
                          ? 'Load is enabled in the app'
                          : 'Load is disabled in the app',
                    ),
                    value: isLoadOn,
                    onChanged: (value) {
                      setState(() {
                        isLoadOn = value;
                      });
                    },
                  ),

                  const Divider(),

                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.bolt),
                    title: Text('Current Load Power'),
                    trailing: Text(
                      '15.5 W',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),
// Torch Control Card
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(
                    Icons.flashlight_on,
                    size: 50,
                    color: isTorchOn ? Colors.orange : Colors.grey,
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Emergency Torch',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    isTorchOn ? 'TORCH ON' : 'TORCH OFF',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isTorchOn ? Colors.orange : Colors.grey,
                    ),
                  ),

                  const SizedBox(height: 8),

                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Torch Power'),
                    subtitle: Text(
                      isTorchOn
                          ? 'Torch is enabled in the app'
                          : 'Torch is disabled in the app',
                    ),
                    value: isTorchOn,
                    onChanged: (value) {
                      setState(() {
                        isTorchOn = value;
                      });
                    },
                  ),

                  const Divider(),

                  const Text(
                    'Hardware connection will be added later.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),
          // Control Mode
          const Text(
            'Control Mode',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                RadioGroup<bool>(
                  groupValue: automaticMode,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        automaticMode = value;
                      });
                    }
                  },
                  child: const Column(
                    children: [
                      RadioListTile<bool>(
                        title: Text('Automatic Mode'),
                        subtitle: Text(
                          'Intended for automatic power management',
                        ),
                        value: true,
                      ),
                      RadioListTile<bool>(
                        title: Text('Manual Mode'),
                        subtitle: Text(
                          'Intended for user-controlled operation',
                        ),
                        value: false,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Battery Status
          const Text(
            'System Status',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.battery_charging_full,
                    color: Colors.green,
                  ),
                  title: Text('Battery Level'),
                  trailing: Text(
                    '82%',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),

                Divider(height: 1),

                ListTile(
                  leading: Icon(
                    Icons.shield,
                    color: Colors.green,
                  ),
                  title: Text('Safety Status'),
                  trailing: Text(
                    'Sample',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),

                Divider(height: 1),

                ListTile(
                  leading: Icon(Icons.wifi),
                  title: Text('Hardware Connection'),
                  trailing: Text(
                    'Not Connected',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Important notice
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.orange,
              ),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  color: Colors.orange,
                ),

                SizedBox(width: 10),

                Expanded(
                  child: Text(
                    'Demo interface only. Changes affect the app display '
                        'and do not control real hardware. Firebase and ESP32 '
                        'integration will be added in a later step.',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
// --------------------------------------------------
// BATTERY PAGE
// --------------------------------------------------

class BatteryPage extends StatelessWidget {
  const BatteryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Battery Monitoring',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Monitor battery condition and charging status',
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade600,
            ),
          ),

          const SizedBox(height: 24),

          // Main battery indicator
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(
                    Icons.battery_full,
                    size: 70,
                    color: Colors.green,
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    '82%',
                    style: TextStyle(
                      fontSize: 46,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const Text(
                    'Battery Level',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 20),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: const LinearProgressIndicator(
                      value: 0.82,
                      minHeight: 14,
                      backgroundColor: Color(0xFFE0E0E0),
                      color: Colors.green,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha:0.10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.bolt,
                          size: 20,
                          color: Colors.green,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Charging',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),

          // Battery measurements
          const Text(
            'Battery Measurements',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _measurementCard(
                  icon: Icons.bolt,
                  title: 'Voltage',
                  value: '12.6 V',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _measurementCard(
                  icon: Icons.electric_bolt,
                  title: 'Current',
                  value: '2.4 A',
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _measurementCard(
                  icon: Icons.power,
                  title: 'Power',
                  value: '30.2 W',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _measurementCard(
                  icon: Icons.thermostat,
                  title: 'Temperature',
                  value: '31 °C',
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Battery information
          const Text(
            'Battery Information',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          _informationTile(
            Icons.health_and_safety,
            'Battery Health',
            'Good',
          ),

          _informationTile(
            Icons.timer_outlined,
            'Estimated Runtime',
            'Calculating...',
          ),

          _informationTile(
            Icons.history,
            'Charging History',
            'Available after data collection',
          ),

          const SizedBox(height: 20),

          Center(
            child: Text(
              'Battery values are currently sample values',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // MEASUREMENT CARD
  // --------------------------------------------------

  Widget _measurementCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              icon,
              size: 30,
            ),

            const SizedBox(height: 10),

            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // INFORMATION TILE
  // --------------------------------------------------

  Widget _informationTile(
      IconData icon,
      String title,
      String value,
      ) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          size: 28,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}


// --------------------------------------------------
// SETTINGS PAGE
// --------------------------------------------------


class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool batteryAlerts = true;
  bool chargingAlerts = true;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Settings',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Manage your power station preferences',
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade600,
            ),
          ),

          const SizedBox(height: 24),

          // Device Information
          const Text(
            'Device Information',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.solar_power,
                    color: Colors.orange,
                  ),
                  title: Text('Device Name'),
                  subtitle: Text('Smart Solar Power Station'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.wifi,
                    color: Colors.grey,
                  ),
                  title: Text('Connection Status'),
                  subtitle: Text('Not Connected'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Notifications
          const Text(
            'Notifications',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(
                    Icons.battery_alert,
                    color: Colors.orange,
                  ),
                  title: const Text('Low Battery Alert'),
                  subtitle: const Text(
                    'Alert when battery level is low',
                  ),
                  value: batteryAlerts,
                  onChanged: (value) {
                    setState(() {
                      batteryAlerts = value;
                    });
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(
                    Icons.bolt,
                    color: Colors.green,
                  ),
                  title: const Text('Charging Alert'),
                  subtitle: const Text(
                    'Alert when charging is complete',
                  ),
                  value: chargingAlerts,
                  onChanged: (value) {
                    setState(() {
                      chargingAlerts = value;
                    });
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // About Application
          const Text(
            'About Application',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.solar_power,
                    color: Colors.orange,
                  ),
                  title: Text('Smart Portable IoT-Based '
                      'Solar Emergency Power Station'),
                  subtitle: Text('Project Information'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.info_outline,
                    color: Colors.blue,
                  ),
                  title: Text('App Version'),
                  subtitle: Text('Version 1.0.0'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Center(
            child: Text(
              'Powered by Solar Energy',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

final List<Widget> pages = [
  HomePage(),
  StatisticsPage(),
  BatteryPage(),
  SettingsPage(),
  ControlPage(),
];