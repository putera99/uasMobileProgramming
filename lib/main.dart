import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'bindings/initial_binding.dart';
import 'routes/app_routes.dart';
import 'theme/app_theme.dart';
import 'views/splash_view.dart';
import 'views/login_view.dart';
import 'views/register_view.dart';
import 'views/home_view.dart';
import 'views/event_list_view.dart';
import 'views/event_form_view.dart';
import 'views/event_detail_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  runApp(EventHubApp());
}

class EventHubApp extends StatelessWidget {
  const EventHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'EventHub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialBinding: InitialBinding(),
      initialRoute: AppRoutes.splash,
      getPages: [
        GetPage(
          name: AppRoutes.splash,
          page: () => const SplashView(),
        ),
        GetPage(
          name: AppRoutes.login,
          page: () => LoginView(),
        ),
        GetPage(
          name: AppRoutes.register,
          page: () => RegisterView(),
        ),
        GetPage(
          name: AppRoutes.home,
          page: () => HomeView(),
        ),
        GetPage(
          name: AppRoutes.eventList,
          page: () => EventListView(),
        ),
        GetPage(
          name: AppRoutes.eventForm,
          page: () => EventFormView(),
        ),
        GetPage(
          name: AppRoutes.eventDetail,
          page: () => const EventDetailView(),
        ),
      ],
    );
  }
}
