// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Marquee';

  @override
  String get onboardingTitle1 => 'Your Cinematic Universe';

  @override
  String get onboardingBody1 =>
      'A private space to collect and remember every film and show that moves you.';

  @override
  String get onboardingTitle2 => 'Build Your Library';

  @override
  String get onboardingBody2 =>
      'Create custom collections. Watched, favorites, mood boards — your rules, your categories.';

  @override
  String get onboardingTitle3 => 'Everything in One Place';

  @override
  String get onboardingBody3 =>
      'Search millions of titles instantly and keep them organized, beautifully.';

  @override
  String get getStarted => 'Get Started';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get collections => 'Collections';

  @override
  String get newCollection => 'New Collection';

  @override
  String get collectionName => 'Collection Name';

  @override
  String get collectionDescription => 'Description (optional)';

  @override
  String get create => 'Create';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get save => 'Save';

  @override
  String items(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString titles',
      one: '1 title',
      zero: 'Empty',
    );
    return '$_temp0';
  }

  @override
  String get homeEmptyTitle => 'Start Your Library';

  @override
  String get homeEmptyBody =>
      'Create your first collection and begin curating your cinematic universe.';

  @override
  String get collectionEmptyTitle => 'Nothing here yet';

  @override
  String get collectionEmptyBody =>
      'Search for movies or shows to add to this collection.';

  @override
  String get addToCollection => 'Add to Collection';

  @override
  String get removeFromCollection => 'Remove';

  @override
  String get markWatched => 'Mark as Watched';

  @override
  String get markUnwatched => 'Mark as Unwatched';

  @override
  String get yourScore => 'Your Score';

  @override
  String get yourNotes => 'Your Notes';

  @override
  String get notesHint => 'What did you think?';

  @override
  String get search => 'Search';

  @override
  String get searchHint => 'Movies, shows, people…';

  @override
  String get searchEmptyTitle => 'Discover Something New';

  @override
  String get searchEmptyBody =>
      'Search across millions of films and TV shows from TMDB.';

  @override
  String noResults(String query) {
    return 'No results for \"$query\"';
  }

  @override
  String get movie => 'Movie';

  @override
  String get tvShow => 'TV Show';

  @override
  String get director => 'Director';

  @override
  String get creator => 'Creator';

  @override
  String get cast => 'Cast';

  @override
  String get genres => 'Genres';

  @override
  String get overview => 'Overview';

  @override
  String get runtime => 'Runtime';

  @override
  String seasons(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Seasons',
      one: '1 Season',
    );
    return '$_temp0';
  }

  @override
  String episodes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Episodes',
      one: '1 Episode',
    );
    return '$_temp0';
  }

  @override
  String get settings => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get langEnglish => 'English';

  @override
  String get langTurkish => 'Türkçe';

  @override
  String get dataManagement => 'Data';

  @override
  String get exportLibrary => 'Export Library';

  @override
  String get importLibrary => 'Import Library';

  @override
  String get about => 'About';

  @override
  String get tmdbAttribution =>
      'This product uses the TMDB API but is not endorsed or certified by TMDB.';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get sortBy => 'Sort By';

  @override
  String get sortRecentlyAdded => 'Recently Added';

  @override
  String get sortReleaseDate => 'Release Date';

  @override
  String get sortRating => 'Rating';

  @override
  String get sortAlphabetical => 'Alphabetical';

  @override
  String get viewGrid => 'Grid';

  @override
  String get viewList => 'List';

  @override
  String addedToCollection(String name) {
    return 'Added to $name';
  }

  @override
  String removedFromCollection(String name) {
    return 'Removed from $name';
  }

  @override
  String deleteCollectionConfirm(String name) {
    return 'Delete \"$name\"? This won\'t remove the titles from your library.';
  }
}
