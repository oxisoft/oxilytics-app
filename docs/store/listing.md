# OxiLytics store listing (App Store + Google Play)

Source of truth for the store texts. English (en-US) and Russian (ru / ru-RU).
Published text: no em dashes. Limits: App Store name 30, subtitle 30, keywords 100,
promotional text 170, description 4000; Play title 30, short description 80, full 4000.

## en-US

**Name / title:** OxiLytics

**Subtitle (App Store):** App Store and Play stats

**Short description (Play):** Your App Store and Google Play numbers from your own OxiLytics server.

**Promotional text (App Store):** Downloads, crashes, ratings and reviews of all your apps on both stores, in one read-only view of your own self-hosted OxiLytics server.

**Keywords (App Store):** app analytics,downloads,app store connect,google play console,reviews,ratings,crashes,indie,self-hosted

**Description:**

OxiLytics is the companion app for OxiLytics, the open-source analytics server you run yourself. It shows how all of your apps are doing on the App Store and Google Play, side by side, wherever you are.

What you see
- Portfolio dashboard: downloads, crashes, ratings and reviews of every app, totals and trends against the previous period.
- Every product in one place: the iOS, Android and macOS versions of an app counted together.
- Countries, platforms and daily charts.
- Latest reviews from both stores.
- Sync status of your server, so you know how fresh the numbers are.

Private by design
- The app talks only to your own server. No account with us, no tracking, no ads, no third-party SDKs.
- Read-only: it cannot change anything on your server. Pairing creates a read-only token you can revoke at any time.

Getting started
1. Run OxiLytics on your server (free, MIT licensed: github.com/oxisoft/oxilytics).
2. In the web app open My profile, then Pair a device, and scan the QR code with the app.

Light and dark theme follow your system. English and Russian.

## ru

**Name / title:** OxiLytics

**Subtitle (App Store):** Статистика App Store и Play

**Short description (Play):** Цифры App Store и Google Play с вашего собственного сервера OxiLytics.

**Promotional text (App Store):** Загрузки, сбои, оценки и отзывы всех ваших приложений в обоих магазинах на одном экране. Только чтение, данные с вашего сервера OxiLytics.

**Keywords (App Store):** аналитика приложений,загрузки,app store connect,google play console,отзывы,оценки,сбои

**Description:**

OxiLytics: мобильное приложение для OxiLytics, открытого сервера аналитики, который вы разворачиваете у себя. Оно показывает, как идут дела у всех ваших приложений в App Store и Google Play, где бы вы ни были.

Что внутри
- Сводка по всем приложениям: загрузки, сбои, оценки и отзывы, итоги и динамика по сравнению с прошлым периодом.
- Каждый продукт целиком: версии для iOS, Android и macOS считаются вместе.
- Страны, платформы и графики по дням.
- Свежие отзывы из обоих магазинов.
- Состояние синхронизации сервера, чтобы вы знали, насколько свежие цифры.

Приватность с самого начала
- Приложение обращается только к вашему серверу. Без аккаунта у нас, без слежки, без рекламы и сторонних SDK.
- Только чтение: приложение ничего не может изменить на сервере. При подключении создаётся токен только для чтения, его можно отозвать в любой момент.

Как начать
1. Запустите OxiLytics на своём сервере (бесплатно, лицензия MIT: github.com/oxisoft/oxilytics).
2. В веб-версии откройте My profile, затем Pair a device, и отсканируйте QR-код в приложении.

Светлая и тёмная тема следуют настройкам системы. Английский и русский языки.

## Privacy

- App Store privacy label: Data Not Collected.
- Play Data safety: no data collected, no data shared; data in transit encrypted (HTTPS to the
  user's own server).
- Privacy policy URL: https://oxilytics.com/privacy/ (check it exists before submission).

## Review notes (App Store / Play)

The app needs an OxiLytics server. For review, create a dedicated read-only token on
analytics.oxisoft.io per submission (never in git), revoke the previous one, and paste the
server URL + token into the review notes: "Open the app, enter the server address and the
API token on the Connect your server screen, tap Connect."
