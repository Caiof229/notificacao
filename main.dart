import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

void main() => runApp(const MaterialApp(home: AccelerometerPage()));

class AccelerometerPage extends StatefulWidget {
  const AccelerometerPage({super.key});

  @override
  State<AccelerometerPage> createState() => _AccelerometerPageState();
}

class _AccelerometerPageState extends State<AccelerometerPage> {
  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
  bool _isBrusque = false;

  @override
  void initState() {
    super.initState();
    _setupNotifications();
  }

  Future<void> _setupNotifications() async {
    const androidSetting = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSetting = DarwinInitializationSettings();
    const initSettings = InitializationSettings(android: androidSetting, iOS: iosSetting);
    await _notificationsPlugin.initialize(initSettings);
  }

  Future<void> _showNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'movimento_id', 'Alertas de Movimento',
      importance: Importance.max,
      priority: Priority.high,
    );
    const notificationDetails = NotificationDetails(android: androidDetails);
    await _notificationsPlugin.show(0, '⚠️ Movimento Detectado', 'Notificação de teste!', notificationDetails);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Detector de Velocidade")),
      body: MouseRegion(
        onHover: (event) {
          // Se a distância do movimento for maior que 80 (ajuste conforme o seu mouse)
          if (event.delta.distance > 80) {
            if (!_isBrusque) {
              setState(() => _isBrusque = true);
              _showNotification();

              // O texto some depois de 1.5 segundos
              Future.delayed(const Duration(milliseconds: 1500), () {
                if (mounted) setState(() => _isBrusque = false);
              });
            }
          }
        },
        child: Container(
          width: double.infinity, // Ocupa a tela toda para detectar o mouse
          height: double.infinity,
          color: Colors.transparent, // Fundo invisível
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Aqui está a mágica: o texto só aparece se _isBrusque for true
                if (_isBrusque)
                  const Text(
                    "⚠️ MOVIMENTO BRUSCO DETECTADO!",
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                else
                  const Text("Mova o mouse tranquilamente..."),
                
                const SizedBox(height: 10),
                const Text("Dê um movimento rápido para testar a notificação."),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
