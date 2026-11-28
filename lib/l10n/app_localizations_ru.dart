// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class L10nRu extends L10n {
  L10nRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'OxiLytics';

  @override
  String get navDashboard => 'Обзор';

  @override
  String get navProducts => 'Продукты';

  @override
  String get navReviews => 'Отзывы';

  @override
  String get navSync => 'Синхр.';

  @override
  String get navSettings => 'Настройки';

  @override
  String get connectTitle => 'Подключите свой сервер';

  @override
  String get connectLead =>
      'OxiLytics берёт данные с вашего собственного сервера OxiLytics. Больше они никуда не отправляются.';

  @override
  String get connectUrl => 'Адрес сервера';

  @override
  String get connectUrlHint => 'https://stats.example.com';

  @override
  String get connectToken => 'API-токен';

  @override
  String get connectTokenHint =>
      'Токен только для чтения: My profile → API tokens';

  @override
  String get connectName => 'Название (необязательно)';

  @override
  String get connectNameHint => 'Работа, Личный…';

  @override
  String get connectButton => 'Подключить';

  @override
  String get connectChecking => 'Проверяю…';

  @override
  String get connectHelp =>
      'Чтобы ввести вручную: в веб-версии OxiLytics откройте My profile → API tokens и создайте токен только для чтения для этого устройства.';

  @override
  String get connectAllowInsecure =>
      'Разрешить обычный HTTP (только для сервера в вашей локальной сети)';

  @override
  String get errInvalidUrl => 'Введите полный адрес, начиная с https://';

  @override
  String get errHttpsOnly =>
      'Разрешён только https://, кроме серверов в локальной сети с переключателем ниже.';

  @override
  String get errUnauthorized =>
      'Сервер отклонил токен. Создайте новый и попробуйте снова.';

  @override
  String get errNotOxiLytics => 'По этому адресу отвечает не сервер OxiLytics.';

  @override
  String errNetwork(String detail) {
    return 'Сервер недоступен: $detail';
  }

  @override
  String errServer(int code) {
    return 'Сервер ответил ошибкой ($code).';
  }

  @override
  String get errSetupMode =>
      'Сервер в режиме настройки: сначала подключите магазин в веб-версии.';

  @override
  String get retry => 'Повторить';

  @override
  String get period7 => '7 дней';

  @override
  String get period30 => '30 дней';

  @override
  String get period90 => '90 дней';

  @override
  String get period365 => '12 месяцев';

  @override
  String get platformAll => 'Все платформы';

  @override
  String get platformIos => 'iOS';

  @override
  String get platformMacos => 'macOS';

  @override
  String get platformAndroid => 'Android';

  @override
  String get kpiDownloads => 'Загрузки';

  @override
  String get kpiRedownloads => 'Повторные загрузки';

  @override
  String get kpiUninstalls => 'Удаления';

  @override
  String get kpiCrashes => 'Сбои';

  @override
  String get kpiRating => 'Рейтинг';

  @override
  String get kpiReviews => 'Новые отзывы';

  @override
  String vsPrevious(int days) {
    return 'к предыдущим $days дн.';
  }

  @override
  String get noPrevious => 'нет данных за прошлый период';

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count отзыва',
      many: '$count отзывов',
      few: '$count отзыва',
      one: '$count отзыв',
      zero: 'нет отзывов',
    );
    return '$_temp0';
  }

  @override
  String onlyStore(String store) {
    return 'только $store';
  }

  @override
  String get chartDownloads => 'Загрузки по платформам';

  @override
  String get topProducts => 'Лучшие продукты';

  @override
  String get topCountries => 'Лучшие страны';

  @override
  String get seeAll => 'Все';

  @override
  String get noData => 'За этот период данных пока нет.';

  @override
  String asOf(String time) {
    return 'на $time';
  }

  @override
  String get offline => 'Нет связи: показаны сохранённые данные';

  @override
  String get productsTitle => 'Продукты';

  @override
  String get productsEmpty =>
      'Продуктов пока нет. Объедините приложения из магазинов в продукты в веб-версии.';

  @override
  String productPlatforms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count платформы',
      many: '$count платформ',
      few: '$count платформы',
      one: '$count платформа',
    );
    return '$_temp0';
  }

  @override
  String lastReview(String date) {
    return 'Последний отзыв $date';
  }

  @override
  String get reviewsTitle => 'Отзывы';

  @override
  String get reviewsEmpty => 'За этот период отзывов нет.';

  @override
  String get reviewNoText => 'Оценка без текста';

  @override
  String reviewVersion(String version) {
    return 'v$version';
  }

  @override
  String get filterAllRatings => 'Все оценки';

  @override
  String get syncTitle => 'Синхронизация';

  @override
  String get syncLast => 'Последняя синхронизация';

  @override
  String get syncNext => 'Следующая по расписанию';

  @override
  String get syncSucceeded => 'Успешно';

  @override
  String get syncFailed => 'Ошибка';

  @override
  String get syncRunning => 'Выполняется';

  @override
  String get syncPartial => 'Частично';

  @override
  String get syncNever => 'Ещё не было';

  @override
  String syncApps(int done, int total) {
    return '$done из $total прил.';
  }

  @override
  String syncRows(int count) {
    return 'строк: $count';
  }

  @override
  String syncFailedBanner(String store) {
    return 'Последняя синхронизация $store завершилась ошибкой';
  }

  @override
  String get storeAppStore => 'App Store';

  @override
  String get storeGooglePlay => 'Google Play';

  @override
  String get syncHistory => 'История';

  @override
  String get syncReadOnlyNote =>
      'Синхронизация идёт на вашем сервере по расписанию. Вручную её можно запустить в веб-версии.';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsServers => 'Серверы';

  @override
  String get settingsAddServer => 'Добавить сервер';

  @override
  String get settingsRemove => 'Удалить';

  @override
  String settingsRemoveConfirm(String name) {
    return 'Удалить $name с этого устройства? Токен будет действовать, пока вы не отзовёте его в веб-версии.';
  }

  @override
  String get cancel => 'Отмена';

  @override
  String get settingsActive => 'Активный';

  @override
  String get settingsAppearance => 'Оформление';

  @override
  String get themeSystem => 'Авто';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get languageSystem => 'Авто';

  @override
  String get settingsAbout => 'О приложении';

  @override
  String get aboutText =>
      'Бесплатно и с открытым кодом по лицензии MIT. Только чтение: приложение ничего не меняет на вашем сервере.';

  @override
  String get aboutSource => 'Исходный код';

  @override
  String get aboutWebsite => 'Сайт';

  @override
  String serverVersion(String version) {
    return 'Сервер $version';
  }

  @override
  String appVersion(String version) {
    return 'Приложение $version';
  }

  @override
  String get pairTitle => 'Подключение по QR-коду';

  @override
  String get pairLead =>
      'В веб-версии OxiLytics откройте My profile → API tokens → Pair a device.';

  @override
  String get pairScan => 'Сканировать QR-код';

  @override
  String get pairPaste => 'Вставить ссылку подключения';

  @override
  String get pairPasteNothing =>
      'В буфере обмена нет ссылки подключения OxiLytics. Сначала скопируйте её в окне «Pair a device».';

  @override
  String get pairOrManual => 'или введите вручную';

  @override
  String get pairCancel => 'Отмена';

  @override
  String get scanTitle => 'Сканирование кода';

  @override
  String get scanTorch => 'Фонарик';

  @override
  String get scanHint => 'Наведите камеру на QR-код в окне «Pair a device».';

  @override
  String get scanWrongCode =>
      'Это не код подключения OxiLytics. Откройте My profile → API tokens → Pair a device.';

  @override
  String get scanNoPermission =>
      'Камера нужна, чтобы прочитать код подключения. Разрешите доступ в Настройках или вставьте ссылку подключения.';

  @override
  String get scanUnavailable =>
      'Камера недоступна. Вставьте ссылку подключения.';

  @override
  String errServerTooOld(String version, String min) {
    return 'На сервере OxiLytics $version. Приложению нужна версия $min или новее: обновите сервер и подключитесь снова.';
  }
}
