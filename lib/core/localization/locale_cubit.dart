
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/core/services/prefs_service.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit()
      : super(
    Locale(
      PrefsService.language == 'ar' ? 'ar' : 'en',
    ),
  );

  Future<void> changeLanguage(String languageCode) async {
    if (isClosed) return;

    if (languageCode != 'en' && languageCode != 'ar') {
      return;
    }

    // Save even if the selected language is already active.
    await PrefsService.setLanguage(languageCode);

    if (!isClosed && state.languageCode != languageCode) {
      emit(Locale(languageCode));
    }
  }

  Future<void> setEnglish() => changeLanguage('en');

  Future<void> setArabic() => changeLanguage('ar');
}
