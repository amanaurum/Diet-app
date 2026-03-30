import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

// ── Provider ──────────────────────────────────────────────────────────────────

final notificationServiceProvider = Provider((_) => NotificationService());

// ── Notification IDs ──────────────────────────────────────────────────────────

class _Ids {
  static const water         = 1001;
  static const morning       = 1002;
  static const eveningWalk   = 1003;
  static const festivalAlert = 1005;
  static const mealLog       = 1007;
  static const weeklyTip     = 1008;
}

// ── Channel IDs ───────────────────────────────────────────────────────────────

class _Channels {
  static const water     = AndroidNotificationChannel(
    'thali_water', 'Water Reminders',
    description: 'Hydration reminders throughout the day',
    importance: Importance.defaultImportance,
  );
  static const meals = AndroidNotificationChannel(
    'thali_meals', 'Meal Reminders',
    description: 'Meal logging and nutrition tips',
    importance: Importance.defaultImportance,
  );
  static const festivals = AndroidNotificationChannel(
    'thali_festivals', 'Festival Tips',
    description: 'Festival food guides and calorie tips',
    importance: Importance.high,
  );
  static const coach = AndroidNotificationChannel(
    'thali_coach', 'Annapurna Coach',
    description: 'Personalized tips from your AI coach',
    importance: Importance.high,
  );
}

// ── Static fallback messages (no network needed) ──────────────────────────────

const _staticWaterNudges = [
  ('💧 Your liver is thirsty', 'It processed everything you ate today. A glass of water is the least you can do. 1 glass = 30 seconds.'),
  ('🥤 Kidneys requesting backup', 'They\'ve been filtering non-stop. 1 glass now = happier kidneys + clearer skin. Chai doesn\'t count!'),
  ('💧 2-hour water check', 'Mild dehydration tanks your focus before you even notice thirst. Beat it now: 1 glass before your next task.'),
  ('🌊 Time to hydrate!', 'Fun fact: drinking water before meals reduces calorie intake by ~75 kcal. Free calorie cut, every single meal.'),
  ('💧 Sip sip hooray', '60% of your body wants a drink. The other 40% is just waiting for chai. Give both sides something good.'),
];

const _staticMorningNudges = [
  ('☀️ Start strong today!', 'Drink 2 glasses before chai. Your metabolism is at its lowest at dawn — water literally wakes it up.'),
  ('🌅 Morning protein window', 'High-protein breakfast = 30% less snacking before lunch. Eggs, paneer, or dahi — 1 of these and you\'re set.'),
  ('☀️ Good morning champion', 'Soak 5 almonds + 2 walnuts last night? Eat them now. 5g protein + omega-3 in 10 seconds. Literally.'),
];

const _staticEveningNudges = [
  ('🌙 Post-dinner walk?', 'Just 15 minutes drops post-meal glucose by 22%. No gym, no equipment. Just your shoes and 15 mins.'),
  ('🍵 4 PM snack intelligence', 'Replace biscuits with 5 makhanas or 1 fruit + handful of almonds. Same satisfaction, 40% fewer calories.'),
  ('🌆 Dinner planning time', 'Lighter dinner = better sleep + faster fat burning overnight. Dal + sabzi + 1-2 rotis hits the sweet spot.'),
];

const _staticFestivalNudges = [
  ('🪔 Festival season ahead', 'Save 150 kcal/day this week = 1,050 kcal buffer. That\'s 12 pieces of kaju katli. Plan now, eat happily later.'),
  ('🎨 Festival food wisdom', 'Have a protein-rich meal before any festival gathering. You\'ll snack 40% less on the sweets table.'),
  ('🕉️ Festive balance tip', 'The \'first plate rule\': fill your plate once with what you actually want to eat — then stop. Prevents mindless seconds.'),
];

const _staticWeeklyTips = [
  ('🎯 Weekly nutrition tip', 'The 80/20 rule: eat well 80% of the time, enjoy freely 20%. That\'s 4 meals clean + 1 fun meal each day. Sustainable.'),
  ('🥗 Sabzi upgrade hack', 'Swap 2 tsp oil for 1 tsp ghee in your sabzi. Saves 100 kcal, tastes better, higher smoke point. Easy win.'),
  ('⏰ The 20-minute rule', 'Your brain takes 20 min to register fullness. Put your phone down. Eat slowly. You\'ll naturally eat less.'),
  ('🫘 Legume power', 'Soaking rajma/chana overnight reduces anti-nutrients by 50% and protein absorption goes up. 5 min effort, big gain.'),
  ('🌙 Dinner timing', 'Eating dinner 3+ hours before bed improves sleep quality AND fat oxidation overnight. Try 7:30 PM this week.'),
  ('💊 Free Vitamin D', '10-15 min of morning sunlight (before 10 AM) gives you Vitamin D most Indians are deficient in. Free supplement!'),
  ('🚶 Walk hack', '3 × 10-min walks spread across the day = same metabolic benefit as 30 min continuous walking. More flexible too.'),
];

// ── Notification Service ──────────────────────────────────────────────────────

class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  final _dio = Dio();
  bool _initialized = false;

  NotificationService();

  Future<void> initialize() async {
    if (_initialized) return;
    tz.initializeTimeZones();

    // Android init
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    // iOS init
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // Create Android channels
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.createNotificationChannel(_Channels.water);
    await androidImpl?.createNotificationChannel(_Channels.meals);
    await androidImpl?.createNotificationChannel(_Channels.festivals);
    await androidImpl?.createNotificationChannel(_Channels.coach);

    _initialized = true;
  }

  // ── Schedule all recurring notifications ─────────────────────────────────

  Future<void> scheduleAll({
    required int waterGoalGlasses,
    required int calGoal,
    required int proteinGoal,
  }) async {
    await initialize();
    await _scheduleWaterReminders(waterGoalGlasses);
    await _scheduleMorningNudge();
    await _scheduleEveningNudge();
    await _scheduleMealLogReminder();
    await _scheduleWeeklyTip();
    await _checkAndScheduleFestivalAlert();
  }

  // ── Cancel all ───────────────────────────────────────────────────────────

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  // ── Water reminders (every 2 hours between 9am-9pm) ──────────────────────

  Future<void> _scheduleWaterReminders(int dailyGlassGoal) async {
    // Cancel existing water reminders
    for (var i = 0; i < 8; i++) {
      await _plugin.cancel(_Ids.water + i);
    }

    // Schedule every 2 hours: 9, 11, 13, 15, 17, 19, 21
    const waterHours = [9, 11, 13, 15, 17, 19, 21];
    for (var i = 0; i < waterHours.length; i++) {
      final (title, body) = _staticWaterNudges[i % _staticWaterNudges.length];
      await _scheduleDaily(
        id: _Ids.water + i,
        hour: waterHours[i],
        minute: 0,
        title: title,
        body: body,
        channelId: 'thali_water',
        payload: 'water',
      );
    }
  }

  // ── Morning nudge (7:30 AM) ───────────────────────────────────────────────

  Future<void> _scheduleMorningNudge() async {
    // Rotate through morning messages by day of week
    final idx = DateTime.now().weekday % _staticMorningNudges.length;
    final (title, body) = _staticMorningNudges[idx];
    await _scheduleDaily(
      id: _Ids.morning,
      hour: 7,
      minute: 30,
      title: title,
      body: body,
      channelId: 'thali_meals',
      payload: 'morning',
    );
  }

  // ── Evening nudge (8:30 PM — post-dinner walk time) ───────────────────────

  Future<void> _scheduleEveningNudge() async {
    final idx = DateTime.now().weekday % _staticEveningNudges.length;
    final (title, body) = _staticEveningNudges[idx];
    await _scheduleDaily(
      id: _Ids.eveningWalk,
      hour: 20,
      minute: 30,
      title: title,
      body: body,
      channelId: 'thali_meals',
      payload: 'evening',
    );
  }

  // ── Meal log reminder (12:30 PM if nothing logged for lunch) ─────────────

  Future<void> _scheduleMealLogReminder() async {
    await _scheduleDaily(
      id: _Ids.mealLog,
      hour: 12,
      minute: 30,
      title: '🍱 Lunch time!',
      body: 'Log what you\'re eating — takes 30 seconds. Your streak is counting on you.',
      channelId: 'thali_meals',
      payload: 'meal_log',
    );
  }

  // ── Weekly tip (Sunday 10 AM) ─────────────────────────────────────────────

  Future<void> _scheduleWeeklyTip() async {
    final idx = (DateTime.now().millisecondsSinceEpoch ~/ 604800000) % _staticWeeklyTips.length;
    final (title, body) = _staticWeeklyTips[idx];
    await _scheduleWeekly(
      id: _Ids.weeklyTip,
      weekday: DateTime.sunday,
      hour: 10,
      minute: 0,
      title: title,
      body: body,
      channelId: 'thali_coach',
      payload: 'weekly_tip',
    );
  }

  // ── Festival alert (3 days before upcoming festival) ────────────────────

  Future<void> _checkAndScheduleFestivalAlert() async {
    // This would be fetched from backend; using static 2026 dates for now
    final festivalsWithDates = <Map<String, dynamic>>[
      {'name': 'Holi',    'emoji': '🎨', 'month': 3,  'day': 1},
      {'name': 'Navratri','emoji': '🕉️', 'month': 4,  'day': 2},
      {'name': 'Diwali',  'emoji': '🪔', 'month': 10, 'day': 19},
      {'name': 'Eid',     'emoji': '🌙', 'month': 3,  'day': 31},
      {'name': 'Onam',    'emoji': '🌸', 'month': 8,  'day': 27},
    ];

    final now = DateTime.now();
    for (final festival in festivalsWithDates) {
      final festDate = DateTime(now.year, festival['month'] as int, festival['day'] as int);
      final alertDate = festDate.subtract(const Duration(days: 3));

      if (alertDate.isAfter(now)) {
        final idx = (festival['month'] as int) % _staticFestivalNudges.length;
        final (title, body) = _staticFestivalNudges[idx];
        await _scheduleOnce(
          id: _Ids.festivalAlert + (festival['month'] as int),
          scheduledDate: alertDate.copyWith(hour: 9, minute: 0),
          title: '${festival['emoji']} ${festival['name']} in 3 days!',
          body: body,
          channelId: 'thali_festivals',
          payload: 'festival_${festival['name']}',
        );
      }
    }
  }

  // ── Dynamic nudge from backend (call when app is opened) ─────────────────

  Future<void> showContextualNudge({
    required String nudgeType,
    required Map<String, dynamic> userContext,
    required String? authToken,
  }) async {
    await initialize();
    if (authToken == null) return;

    try {
      final backendUrl = dotenv.env['BACKEND_URL'] ?? 'http://localhost:8000';
      final res = await _dio.post(
        '$backendUrl/nudges',
        data: {
          'nudge_type': nudgeType,
          ...userContext,
        },
        options: Options(
          headers: {'Authorization': 'Bearer $authToken'},
          sendTimeout: const Duration(seconds: 3),
          receiveTimeout: const Duration(seconds: 5),
        ),
      );

      final title = res.data['title'] as String? ?? '🌿 Thali tip';
      final body  = res.data['body']  as String? ?? 'Open the app to see your tip.';

      await _showImmediate(
        id: 2000 + DateTime.now().millisecond,
        title: title,
        body: body,
        channelId: 'thali_coach',
        payload: nudgeType,
      );
    } catch (_) {
      // Silently fail — nudges are optional
    }
  }

  // ── Water-gap nudge (call from water tracking) ────────────────────────────

  Future<void> scheduleWaterGapNudge(Duration afterDuration) async {
    await initialize();
    final scheduledTime = DateTime.now().add(afterDuration);
    final (title, body) = _staticWaterNudges[DateTime.now().hour % _staticWaterNudges.length];
    await _scheduleOnce(
      id: _Ids.water + 100,
      scheduledDate: scheduledTime,
      title: title,
      body: body,
      channelId: 'thali_water',
      payload: 'water_gap',
    );
  }

  Future<void> cancelWaterGapNudge() async {
    await _plugin.cancel(_Ids.water + 100);
  }

  // ── Low-level helpers ─────────────────────────────────────────────────────

  Future<void> _scheduleDaily({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
    required String channelId,
    String? payload,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    await _plugin.zonedSchedule(
      id, title, body, scheduled,
      NotificationDetails(
        android: AndroidNotificationDetails(channelId, channelId,
          importance: Importance.defaultImportance, priority: Priority.defaultPriority),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: payload,
    );
  }

  Future<void> _scheduleWeekly({
    required int id,
    required int weekday,
    required int hour,
    required int minute,
    required String title,
    required String body,
    required String channelId,
    String? payload,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    while (scheduled.weekday != weekday || scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    await _plugin.zonedSchedule(
      id, title, body, scheduled,
      NotificationDetails(
        android: AndroidNotificationDetails(channelId, channelId,
          importance: Importance.defaultImportance, priority: Priority.defaultPriority),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      payload: payload,
    );
  }

  Future<void> _scheduleOnce({
    required int id,
    required DateTime scheduledDate,
    required String title,
    required String body,
    required String channelId,
    String? payload,
  }) async {
    if (scheduledDate.isBefore(DateTime.now())) return;
    final tzDate = tz.TZDateTime.from(scheduledDate, tz.local);
    await _plugin.zonedSchedule(
      id, title, body, tzDate,
      NotificationDetails(
        android: AndroidNotificationDetails(channelId, channelId,
          importance: Importance.high, priority: Priority.high),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
  }

  Future<void> _showImmediate({
    required int id,
    required String title,
    required String body,
    required String channelId,
    String? payload,
  }) async {
    await _plugin.show(
      id, title, body,
      NotificationDetails(
        android: AndroidNotificationDetails(channelId, channelId,
          importance: Importance.high, priority: Priority.high),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: payload,
    );
  }

  void _onNotificationTap(NotificationResponse response) {
    // Deep-link routing based on payload
    // e.g., payload 'water' → open water screen
    // Handled by app router listening to this stream
  }
}

// ── Extension to copy DateTime with time override ────────────────────────────

extension _DateTimeCopy on DateTime {
  DateTime copyWith({int? hour, int? minute, int? second}) => DateTime(
    year, month, day,
    hour ?? this.hour,
    minute ?? this.minute,
    second ?? this.second,
  );
}
