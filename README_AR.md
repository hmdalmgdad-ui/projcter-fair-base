# Task Management — Flutter + Firebase + Bloc

المشروع يحقق المتطلبات بالصورة: Authentication، CRUD tasks، تعديل حالة الإكمال، StreamBuilder live، وربط كل مستخدم بمهامه عبر Security Rules.

## تقسيم الملفات
- `features/auth/data/services/auth_service.dart`: تسجيل الدخول، التسجيل، الخروج، auth stream.
- `features/auth/presentation/screens/auth_screen.dart`: شاشة تسجيل/دخول.
- `features/tasks/domain/entities/task.dart`: Entity للمهمة.
- `features/tasks/data/services/task_service.dart`: CRUD وStream Firestore.
- `features/tasks/presentation/bloc/task_bloc.dart`: Bloc للأوامر وحالات النجاح/الفشل.
- `features/tasks/presentation/screens/home_screen.dart`: الشاشة الرئيسية، StreamBuilder، dialogs.
- `features/tasks/presentation/widgets/task_item.dart`: عنصر مهمة.
- `core/theme/app_theme.dart`: الثيم.
- `firestore.rules`: قواعد أمان المستخدم.

## إعداد وتشغيل Firebase
1. أنشئ Firebase project من Console.
2. فعّل Authentication > Sign-in method > Email/Password.
3. أنشئ Firestore Database.
4. ثبت FlutterFire CLI وشغل:
   `dart pub global activate flutterfire_cli`
   `flutterfire configure`
5. ملف `lib/firebase_options.dart` مضمن ومهيأ لـ Android.
   `import 'firebase_options.dart';`
   واستبدل Firebase.initializeApp() بـ:
   `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`
6. انشر محتوى `firestore.rules` إلى صفحة Firestore > Rules.
7. من terminal:
   `flutter pub get`
   `flutter run`

## مسار البيانات
`users/{uid}/tasks/{taskId}`
- ownerId: String
- title: String
- description: String
- isCompleted: bool
- createdAt: Timestamp

## تنبيه
لا تستخدم قواعد Firestore المفتوحة للعامة. يجب نشر Security Rules أعلاه قبل اختبار العمليات.
