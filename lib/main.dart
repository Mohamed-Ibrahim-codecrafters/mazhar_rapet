import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'brand.dart';
import 'firebase_options.dart';
import 'go_program.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? startupError;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    startupError = 'تعذر الاتصال بالخدمة، أعد تحميل الصفحة.';
  }
  runApp(Mazhar_Clients(startupError: startupError));
}

class Mazhar_Clients extends StatelessWidget {
  final String? startupError;

  const Mazhar_Clients({super.key, this.startupError});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: const Locale('ar', 'AE'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar', 'AE')],
      debugShowCheckedModeBanner: false,
      title: 'استعلام العملاء | تبر TIBR',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: BrandColors.teal,
          brightness: Brightness.light,
        ).copyWith(
          primary: BrandColors.teal,
          secondary: BrandColors.gold,
          surface: BrandColors.surface,
          onSurface: BrandColors.ink,
        ),
        scaffoldBackgroundColor: Colors.transparent,
        fontFamily: 'Amiri',
        textTheme: const TextTheme().apply(
          bodyColor: BrandColors.ink,
          displayColor: BrandColors.ink,
          fontFamily: 'Amiri',
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: BrandColors.teal,
          foregroundColor: Colors.white,
          iconTheme: IconThemeData(color: BrandColors.gold),
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: BrandColors.surface,
          hintStyle: const TextStyle(color: BrandColors.muted),
          labelStyle: const TextStyle(color: BrandColors.teal),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: BrandColors.outline),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: BrandColors.teal, width: 1.5),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: BrandColors.teal,
            foregroundColor: Colors.white,
            textStyle: const TextStyle(fontFamily: 'Amiri', fontWeight: FontWeight.bold),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ),
      builder: (context, child) {
        return FocusableActionDetector(
          autofocus: true,
          shortcuts: <LogicalKeySet, Intent>{
            LogicalKeySet(LogicalKeyboardKey.enter): const ConfirmIntent(),
          },
          actions: <Type, Action<Intent>>{ConfirmIntent: _ConfirmAction()},
          child: Container(
            decoration: const BoxDecoration(gradient: BrandGradients.page),
            child: child ?? const SizedBox(),
          ),
        );
      },
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: startupError == null
            ? const GoProgram()
            : _StartupError(message: startupError!),
      ),
    );
  }
}

class _StartupError extends StatelessWidget {
  final String message;
  const _StartupError({required this.message});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: BrandColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: BrandColors.gold),
            ),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: BrandColors.deepTeal, fontSize: 18),
            ),
          ),
        ),
      );
}

// ===== اختصار Enter =====
class ConfirmIntent extends Intent {
  const ConfirmIntent();
}

class _ConfirmAction extends Action<ConfirmIntent> {
  @override
  void invoke(covariant ConfirmIntent intent) {
    final focusNode = FocusManager.instance.primaryFocus;
    if (focusNode != null) {
      final context = focusNode.context;

      if (context != null) {
        final button = _findFocusedButton(context);
        if (button != null) {
          button.onPressed?.call();
          return;
        }

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("تم الضغط على Enter")));
      }
    }
  }

  ButtonStyleButton? _findFocusedButton(BuildContext context) {
    ButtonStyleButton? focusedButton;
    void visitor(Element element) {
      if (element.widget is ButtonStyleButton) {
        final button = element.widget as ButtonStyleButton;
        if ((button.focusNode?.hasFocus ?? false) && button.onPressed != null) {
          focusedButton = button;
        }
      }
      element.visitChildren(visitor);
    }

    context.visitChildElements(visitor);
    return focusedButton;
  }
}
