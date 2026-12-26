# FACEIT Watch

Стильное приложение для **Apple Watch Series 6, 7, 8** (watchOS 9+) и приложение-компаньон для **iPhone** (iOS 16+) на **SwiftUI** с тёмным OLED-интерфейсом и красными акцентами в стиле FACEIT.

---

## Возможности (официальный FACEIT Data API v4)

- Текущий **Elo** и круговой индикатор прогресса до следующего уровня.
- Уровень FACEIT (**1–10**) с фирменным цветовым бейджем.
- Статистика **побед и поражений (W / L)**.
- **Win Rate** в процентах, **общее количество матчей**, средний **K/D** и **HS%**.
- Полоса формы за последние 5 матчей (`W` / `L`).
- Экран **последних матчей**: карта, счёт, K/D/A, K/D и время окончания.
- **Уведомления** на Apple Watch при изменении Elo и завершении нового матча.
- Встроенный **демо-режим** и синхронизация FACEIT API Key с iPhone на часы через `WatchConnectivity`.

---

## Шаг 1. Получите FACEIT API Key (бесплатно)

1. Перейдите на [developers.faceit.com](https://developers.faceit.com/) и войдите в аккаунт FACEIT.
2. Откройте **App Studio** → создайте новое приложение.
3. Перейдите в **API Keys** → **Create** → выберите **Server-side API Key**.
4. Скопируйте ключ и укажите его вместе со своим точным никнеймом FACEIT в приложении **FACEIT Watch** на iPhone.

---

## Шаг 2. Установка на Apple Watch через Xcode (работает с бесплатным Apple ID)

1. На Mac установите **Xcode 15+** и **XcodeGen**:
   ```bash
   brew install xcodegen
   ```
2. В папке проекта выполните:
   ```bash
   xcodegen generate
   open FaceitSteamWatch.xcodeproj
   ```
3. В Xcode откройте настройки проекта → **Signing & Capabilities** для обоих таргетов (`FaceitSteamCompanion` и `FaceitSteamWatchApp`):
   - Включите **Automatically manage signing** и выберите свой **Team** (можно бесплатный Apple ID).
   - Измените **Bundle Identifier** на уникальный (например, `com.вашник.faceitwatch` и `com.вашник.faceitwatch.watchkitapp`).
   - В `FaceitSteamWatchApp/Info.plist` укажите тот же iOS Bundle ID в ключе `WKCompanionAppBundleIdentifier`.
4. Включите **Режим разработчика (Developer Mode)** на iPhone и на Apple Watch (*Настройки → Конфиденциальность и безопасность → Режим разработчика*).
5. Подключите iPhone кабелем к Mac, выберите схему **`FaceitSteamWatchApp`** и ваши **Apple Watch**, нажмите **Run (▶)**.
6. Откройте **FACEIT Watch** на iPhone → **Настройки** → введите никнейм и API Key, отключите «Демо-режим» и нажмите **«Сохранить и отправить на Apple Watch»**.

---

## Сборка `.ipa` на Windows через GitHub Actions и Sideloadly

> **Важно:** Sideloadly на Windows при установке `.ipa` **автоматически удаляет** встроенное watchOS-приложение (`Watch/*.app`) и устанавливает только iPhone-версию. Чтобы поставить приложение непосредственно на Apple Watch, нужен либо Xcode на Mac, либо загрузка через TestFlight (с платным аккаунтом Apple Developer \$99/год).

Для сборки `FaceitSteamWatch.ipa` с Windows:
1. Загрузите папку проекта в публичный репозиторий на GitHub.
2. Откройте вкладку **Actions** → **Build Unsigned IPA (iOS + watchOS)** → **Run workflow**.
3. Скачайте готовый архив **`FaceitSteamWatch-IPA`** и установите `FaceitSteamWatch.ipa` на iPhone через **Sideloadly**.
