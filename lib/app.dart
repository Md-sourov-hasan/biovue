import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';
import 'core/bindings/controller_binder.dart';
import 'core/utils/theme/theme.dart';
import 'routes/app_routes.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, deviceType) {
        return ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (_, child) {
            return GetMaterialApp(
              debugShowCheckedModeBanner: false,
              initialRoute: AppRoute.splashScreen,
              getPages: AppRoute.routes,
              initialBinding: ControllerBinder(),
              themeMode: ThemeMode.light,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              builder: (context, widget) {
                final Widget child = widget ?? const SizedBox.shrink();
                final Widget easyLoadingChild =
                    EasyLoading.init()(context, child);
                final MediaQueryData mediaQueryData =
                    MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(1.0),
                );
                return MediaQuery(
                  data: mediaQueryData,
                  child: easyLoadingChild,
                );
              },
            );
          },
        );
      },
    );
  }
}
