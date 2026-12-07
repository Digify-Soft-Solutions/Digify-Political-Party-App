import 'package:material_ui/material_ui.dart';

enum AppLanguage { hi, en }

class LocaleController extends ChangeNotifier {
  AppLanguage _language = AppLanguage.en;

  AppLanguage get language => _language;
  bool get isHindi => _language == AppLanguage.hi;

  void setLanguage(AppLanguage lang) {
    if (_language == lang) return;
    _language = lang;
    notifyListeners();
  }

  void toggle() {
    _language = _language == AppLanguage.hi ? AppLanguage.en : AppLanguage.hi;
    notifyListeners();
  }
}

class AppLocaleScope extends InheritedNotifier<LocaleController> {
  const AppLocaleScope({
    super.key,
    required LocaleController controller,
    required super.child,
  }) : super(notifier: controller);

  static LocaleController of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AppLocaleScope>();
    assert(scope != null, 'AppLocaleScope not found in widget tree');
    return scope!.notifier!;
  }
}

class BiText {
  const BiText(this.hi, this.en);
  final String hi;
  final String en;

  String resolve(BuildContext context) =>
      AppLocaleScope.of(context).isHindi ? hi : en;
}

class AppStrings {
  AppStrings._();

  static String t(BuildContext context, String hi, String en) =>
      AppLocaleScope.of(context).isHindi ? hi : en;
}

