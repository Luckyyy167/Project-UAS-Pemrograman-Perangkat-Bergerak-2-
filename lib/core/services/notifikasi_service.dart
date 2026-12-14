import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotifikasiService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> init() async {
    if (kIsWeb || _initialized) return;

    tz.initializeTimeZones();

    final zona = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zona.identifier));

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );

    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  Future<bool?> mintaIzinNotifikasi() async {
    if (kIsWeb) return true;
    await init();

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    return android?.requestNotificationsPermission();
  }

  /// Menampilkan popup notifikasi langsung (untuk tugas yang sudah lewat tenggat)
  Future<void> tampilkanNotifikasiLangsung({
    required int id,
    required String judul,
    required String isi,
  }) async {
    if (kIsWeb) return;
    await init();

    await _plugin.show(
      id: id,
      title: judul,
      body: isi,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'pengingat_tugas',
          'Pengingat Tugas',
          channelDescription: 'Notifikasi pengingat tenggat tugas',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }

  Future<void> jadwalkanNotifikasi({
    required int id,
    required String judul,
    required String isi,
    required DateTime waktu,
  }) async {
    if (kIsWeb) return;
    await init();

    if (!waktu.isAfter(DateTime.now())) return;

    await _plugin.zonedSchedule(
      id: id,
      title: judul,
      body: isi,
      scheduledDate: tz.TZDateTime.from(waktu, tz.local),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'pengingat_tugas',
          'Pengingat Tugas',
          channelDescription: 'Notifikasi pengingat tenggat tugas',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> batalkanNotifikasi(int id) async {
    if (kIsWeb) return;
    await _plugin.cancel(id: id);
  }

  Future<void> batalkanNotifikasiTugas(int tugasId) async {
    if (kIsWeb) return;
    await batalkanNotifikasi(tugasId * 10 + 1);
    await batalkanNotifikasi(tugasId * 10 + 2);
    await batalkanNotifikasi(tugasId * 10 + 3);
  }

  Future<void> batalkanSemuaNotifikasi() async {
    if (kIsWeb) return;
    await _plugin.cancelAll();
  }
}