import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';

class BasicInfoState {
  const BasicInfoState({
    this.useIndicator = false,
    this.indicatorPort = '',
    this.plant = '',
    this.id = '',
    this.lang = 'KOR',
    this.locale = const Locale('ko'),
  });
  final bool useIndicator;
  final String indicatorPort;
  final String plant;
  final String id;
  final String lang;
  final Locale locale;

  String get initializePassword => '74882987';
  String get licenseType => 'PYRAON-DPC-MGLOB';

  BasicInfoState copyWith({
    bool? useIndicator,
    String? indicatorPort,
    String? plant,
    String? id,
    String? lang,
    Locale? locale,
  }) {
    return BasicInfoState(
      useIndicator: useIndicator ?? this.useIndicator,
      indicatorPort: indicatorPort ?? this.indicatorPort,
      plant: plant ?? this.plant,
      id: id ?? this.id,
      lang: lang ?? this.lang,
      locale: locale ?? this.locale,
    );
  }
}

class BasicInfoNotifier extends Notifier<BasicInfoState> {
  @override
  BasicInfoState build() => const BasicInfoState();

  void setUseIndicator(bool useIndicator) =>
      state = state.copyWith(useIndicator: useIndicator);

  void setIndicatorPort(String port) => state = state.copyWith(indicatorPort: port);

  void setPlant(String plant) => state = state.copyWith(plant: plant);

  void setId(String id) => state = state.copyWith(id: id);

  void setLang(String lang) => state = state.copyWith(lang: lang);

  void setLocale(Locale newLocale) {
    if (!AppLocalizations.supportedLocales.contains(newLocale)) return;
    final lang = switch (newLocale.languageCode) {
      'ko' => 'KOR',
      'en' => 'ENU',
      'zh' => 'CHN',
      'ja' => 'JPN',
      _ => 'KOR',
    };
    state = state.copyWith(locale: newLocale, lang: lang);
  }

}

final basicInfoProvider = NotifierProvider<BasicInfoNotifier, BasicInfoState>(
  BasicInfoNotifier.new,
);
