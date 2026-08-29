// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Marquee';

  @override
  String get onboardingTitle1 => 'Sinematik Evrenin';

  @override
  String get onboardingBody1 =>
      'Her izlediğin filmi ve diziyi kaydettiğin özel bir alan.';

  @override
  String get onboardingTitle2 => 'Kütüphenini Oluştur';

  @override
  String get onboardingBody2 =>
      'Özel koleksiyonlar oluştur. İzlendi, favoriler, ruh hali listeleri — senin kuralların, senin kategorilerin.';

  @override
  String get onboardingTitle3 => 'Her Şey Bir Arada';

  @override
  String get onboardingBody3 =>
      'Milyonlarca filmde anında arama yap ve güzel bir şekilde düzenle.';

  @override
  String get getStarted => 'Başlayalım';

  @override
  String get skip => 'Geç';

  @override
  String get next => 'İleri';

  @override
  String get collections => 'Koleksiyonlar';

  @override
  String get newCollection => 'Yeni Koleksiyon';

  @override
  String get collectionName => 'Koleksiyon Adı';

  @override
  String get collectionDescription => 'Açıklama (isteğe bağlı)';

  @override
  String get create => 'Oluştur';

  @override
  String get cancel => 'İptal';

  @override
  String get delete => 'Sil';

  @override
  String get edit => 'Düzenle';

  @override
  String get save => 'Kaydet';

  @override
  String items(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString içerik',
      one: '1 içerik',
      zero: 'Boş',
    );
    return '$_temp0';
  }

  @override
  String get homeEmptyTitle => 'Kütüphenini Başlat';

  @override
  String get homeEmptyBody =>
      'İlk koleksiyonunu oluştur ve sinematik evrenini derlemeye başla.';

  @override
  String get collectionEmptyTitle => 'Henüz içerik yok';

  @override
  String get collectionEmptyBody =>
      'Bu koleksiyona eklemek için film veya dizi ara.';

  @override
  String get addToCollection => 'Koleksiyona Ekle';

  @override
  String get removeFromCollection => 'Kaldır';

  @override
  String get markWatched => 'İzlendi Olarak İşaretle';

  @override
  String get markUnwatched => 'İzlenmedi Olarak İşaretle';

  @override
  String get yourScore => 'Puanın';

  @override
  String get yourNotes => 'Notların';

  @override
  String get notesHint => 'Ne düşündün?';

  @override
  String get search => 'Ara';

  @override
  String get searchHint => 'Film, dizi, kişi…';

  @override
  String get searchEmptyTitle => 'Yeni Bir Şey Keşfet';

  @override
  String get searchEmptyBody =>
      'TMDB\'den milyonlarca film ve dizide arama yap.';

  @override
  String noResults(String query) {
    return '\"$query\" için sonuç bulunamadı';
  }

  @override
  String get movie => 'Film';

  @override
  String get tvShow => 'Dizi';

  @override
  String get director => 'Yönetmen';

  @override
  String get creator => 'Yaratıcı';

  @override
  String get cast => 'Oyuncular';

  @override
  String get genres => 'Türler';

  @override
  String get overview => 'Özet';

  @override
  String get runtime => 'Süre';

  @override
  String seasons(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sezon',
      one: '1 Sezon',
    );
    return '$_temp0';
  }

  @override
  String episodes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bölüm',
      one: '1 Bölüm',
    );
    return '$_temp0';
  }

  @override
  String get settings => 'Ayarlar';

  @override
  String get appearance => 'Görünüm';

  @override
  String get theme => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get language => 'Dil';

  @override
  String get langEnglish => 'English';

  @override
  String get langTurkish => 'Türkçe';

  @override
  String get dataManagement => 'Veri';

  @override
  String get exportLibrary => 'Kütüphaneyi Dışa Aktar';

  @override
  String get importLibrary => 'Kütüphaneyi İçe Aktar';

  @override
  String get about => 'Hakkında';

  @override
  String get tmdbAttribution =>
      'Bu uygulama TMDB API\'sini kullanmaktadır ancak TMDB tarafından onaylanmamıştır.';

  @override
  String version(String version) {
    return 'Sürüm $version';
  }

  @override
  String get sortBy => 'Sırala';

  @override
  String get sortRecentlyAdded => 'Son Eklenen';

  @override
  String get sortReleaseDate => 'Çıkış Tarihi';

  @override
  String get sortRating => 'Puan';

  @override
  String get sortAlphabetical => 'Alfabetik';

  @override
  String get viewGrid => 'Izgara';

  @override
  String get viewList => 'Liste';

  @override
  String addedToCollection(String name) {
    return '$name koleksiyonuna eklendi';
  }

  @override
  String removedFromCollection(String name) {
    return '$name koleksiyonundan kaldırıldı';
  }

  @override
  String deleteCollectionConfirm(String name) {
    return '\"$name\" silinsin mi? İçerikler kütüphanden kaldırılmaz.';
  }
}
