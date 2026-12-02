# Sweet Factory — Acceptance report

The later [quality audit](QA/quality/REPORT.md) includes the live iPhone Workshop, the successful focused iPad export retest, the applied JSON restore and full packer labels on iPhone 17e, and the final localization and offline audio checks.

## Confectionery workshop and first launch · December 2, 2026

The order desk presents a ticket with samples and targets for three flavors. On the factory floor, roller arrows show direction. Batches follow the simulation, stalled rollers stop, and the packer routes finished packages and rejects to separate trays. Saved lines open as two working blueprints with their measured output.

The three onboarding scenes follow the jelly from the mold to the conveyor and its first ticket. Swiping in either direction changes the contour, palette and layer positions as the finger moves. Back, Next and Skip work without a gesture. Reduce Motion uses still scenes. Completing the introduction opens the working editor for the first contract. Skipping opens the workshop. Both routes are remembered between launches.

## Naming and localization

The app and widget use the exact name **Sweet Factory** in the default and localized bundle names. The launch storyboard, onboarding, workshop, settings, widgets and the export filename use that name. iOS supplies the notification and permission attribution from the app bundle. This project has iPhone and iPad support and a WidgetKit extension. There is no watchOS target.

Coverage includes en-US, en-GB, en-CA, fr-CA, en-AU, de-DE, fr-FR, it-IT, nl-NL, ja-JP, ko-KR, sv-SE, da-DK, nb-NO and fi-FI. Spanish remains supported. The app follows the device or per-app language, uses regional formats and falls back to en-US for unsupported languages. Recipe, workshop and contract IDs are shared across languages. Scratch remains linked to `acc_444` and `com.sweetfactory.app`.

The simulator build and 12 model tests passed. The compiled app and widget were checked for key parity, format tokens, localized content keys and exact naming across all 16 supported language or regional bundles. Foundation resolved every requested region against the compiled app and selected US English for unsupported preferences. See `QA/diorama/tier1-bundle.log`, `QA/diorama/tier1-model.log` and `QA/diorama/tier1-foundation.log`.

## Simulator acceptance · December 2, 2026

The factory pool ran the iPhone 18 Pro and iPad Pro 13-inch sequentially with silent QA enabled. The first phone pass showed that the editor's accessibility container was overwriting individual belt identifiers. Removing the container identifier preserved the real cell labels and allowed both contract journeys to complete. The retried phone build also corrected the order desk heading at narrow widths after reviewing the German and US English captures.

On both devices, the UI tests advanced the onboarding in both directions, entered the real order, placed a belt, and verified relaunch after both completion and skipping. The game tests exercised live batches, the bottleneck, the reject chute, shipment without defects, saved blueprints after relaunch, and packing and delivering a regular order. The language tests opened the real German and Japanese order desks and checked the unsupported-language fallback. The iPad's export-dialog wait timed out, but the foreground script found and decoded the actual file named `Sweet Factory - Records.json` in the disposable iPad. See `QA/diorama/iPad-export.log`.

The final iPhone suite passed 20/20. The iPad suite passed 19/20, with the export-dialog dismissal timeout explained above. Both devices produced a valid export with the canonical filename, and both Home Screen widget galleries opened. The iPhone system notification permission prompt attributed the request to Sweet Factory. The revised iPhone frames show the full order desk heading in German, Japanese and US English fallback.

- [English iPhone/iPad overview](QA/diorama/overview.png)
- [Live iPhone onboarding recording](QA/diorama/iPhone-verified-onboarding.mp4), 39.6 seconds. Intermediate frames around 9–11 seconds show the slow reverse swipe changing the contour, layers and palette before the page commits.
- [German order desk](QA/diorama/screens/iphone-locale-de-DE.png), [Japanese order desk](QA/diorama/screens/iphone-locale-ja-JP.png), and [US English fallback](QA/diorama/screens/iphone-locale-fallback-en-US.png)
- [System permission name](QA/diorama/screens/iphone-notification-brand.png) and [export filename](QA/diorama/screens/iphone-export-picker.png)
- [iPhone XCTest summary](QA/diorama/iPhone-verified-summary.json) and [iPad XCTest summary](QA/diorama/iPad-summary.json)

After reviewing the frames, the packer menu was given room for its full label. The final settings and imported-save wording in the eight new languages was also aligned with the actual file-sharing flow. These follow-up changes passed a serial compile and [compiled-bundle audit](QA/diorama/final-localized-bundle.log) with 256 keys per localization. Those captures predate the follow-up changes. The [quality audit](QA/quality/REPORT.md) contains newer evidence.

The static launch storyboard title was verified in the compiled bundle. The recorded launch showed the branded Home Screen and workshop without holding on the static storyboard. Lock Screen widget placement, delivered notification banners, a separate system Reduce Motion toggle pass, and signed physical-device operation remain unverified.


## Контракты на фруктовое желе · 2 декабря 2026

В «Workshop → Jelly contracts» доступны 100 контрактов в десяти цехах. В каждом есть цели для трёх вкусов, предел площади, порядок ингредиентов, производственный интервал и эталонная схема, которую можно подсмотреть в редакторе. Недельная площадка вычисляется по неделе UTC и обновляется по понедельникам в 00:00 UTC. Приложение вычисляет её без подключения к сети.

В первом контракте игрок восстанавливает три разрыва на ленте, запускает компактный упаковщик и видит затор. В 25 контрактах эталонная схема использует компактный упаковщик в условиях более жёсткого бюджета площади. Пошаговый режим продвигает модель на секунду, полный прогон использует те же шаги. Два сохранённых варианта показывают схему, выпуск в минуту, простой, время блокировки и брак. За выполнение всех трёх целей начисляются внутриигровые монеты. За сдачу без брака выдаются звезда и разовый бонус.

### Приёмка

- У всех 100 эталонных схем проверены целевые объёмы по каждому вкусу. Пошаговый и полный прогоны дали одинаковые результаты, во всех 100 контрактах без брака.
- В первом контракте компактный упаковщик дал 17 из 24 упаковок, 34 секунды блокировки и 4 отбракованные партии. Быстрый упаковщик выполнил все три цели без брака.
- На macOS пройдено 11 тестов модели. Проверены ограничения площади и рецепта, сохранение вариантов A и B, чтение старого сейва, однократное начисление награды, недельный переход UTC и регрессии обычной упаковки. Логи в `QA/contracts/model-xctest.log` и `QA/contracts/model.log`.
- Сборка приложения и UI-тестов для iOS Simulator и неподписанная сборка для физических устройств прошли. На iPhone 18 Pro и iPad Pro 13″ (M5) прошли по 5 проверок, включая редактор и сдачу нового контракта, восстановление вариантов после перезапуска, упаковку и сдачу обычного заказа. Оба прогона выполнены бесшумно на временных устройствах фабричного пула. Сводки `QA/contracts/iPhone-summary.json` и `QA/contracts/iPad-summary.json` и по пять снимков с каждого устройства сохранены в `QA/contracts/`.

## Отчёт по исходной версии

Статус: реализация и локальные сборки готовы. Полная UI-приёмка не завершена: ожидание общего пула остановлено пользователем; повторные прогоны не запускались.

Реализован самостоятельный нативный продукт iPhone + iPad: цех и конвейеры, 8 рецептов со слияниями, склад, три ветви улучшений, косметика, доска заказов с дедлайнами и последовательной упаковкой, ежедневные заказы, ежемесячная Sweet Week, доход и производство по временным меткам. Монеты используются только внутри игры. Все игровые функции работают локально.

Сохранение: атомарный локальный ledger, проверка данных, предыдущая резервная копия; опциональный CloudKit с выбором сейва при конфликте, явным продолжением офлайн и защитой от поздних ответов после отключения синхронизации. Виджеты: small, medium, large и три семейства Lock Screen, без сети, с App Group и переходом к заказам. Live Activity не добавлена согласно индивидуальному ТЗ. Локальные уведомления запрашиваются из настроек после объяснения. Локали EN, FR, ES, IT; 161 строк, InfoPlist-каталог, уведомления, виджеты и ASO. Иконка создана imagegen и сохранена в asset catalog.

Проект: `PetalWorks.xcodeproj`, схема `PetalWorks`, iOS 17.5+, версия 1.2.3 (17). Четыре продуктовых Swift-файла и один тестовый. Отдельный Widget Extension необходим по Apple SDK; дополнительный QA-таргет не входит в продукт. Исходники фабрики и другие проекты не изменялись.

## Подтверждённые проверки

- Сборки приложения и Widget Extension для iOS Simulator и iOS Device без подписи выполнены успешно. Последние release-результаты: `QA/Widget-Device.xcresult` и `QA/Widget-Simulator.xcresult`.
- Восемь XCTest игровой модели: 0 ошибок. Проверены офлайн-доход, идемпотентность, одинаковый результат частых/редких обновлений, защита перевода часов назад, все слияния, улучшения, очередь упаковки, однократная доставка, возврат просроченных сладостей, календарь события и JSON round trip. Лог: `QA/ledger-checks.log`.
- Проверены уникальные 61 UUID проекта, отсутствие совпадений с доступными проектами, наличие всех локалей, отсутствие зависимостей и личных путей в исходниках и release-продуктах. `QA/static-review.json`.
- Первый UI-прогон iPad сохранил реальные скриншоты и сейв: `QA/iPad.xcresult`, `QA/iPad-attachments`, `QA/iPad-save.json`. Проверки модели прошли, UI-переходы выявили несовместимый селектор теста с плавающей панелью iPadOS; селектор исправлен. Эти ошибки не отмечаются как успешная UI-приёмка.
- Повторные iPad и iPhone QA были поставлены в штатную очередь `simulator_pool.py`, но не получили устройство до остановки пользователем. Активных QA-процессов Sweet Factory после остановки не обнаружено. Повторная UI-приёмка остаётся незавершённой.

## Поставка

`Delivery/SweetFactory-source.zip` — переносимые исходники без DerivedData и xcuserdata. `Delivery/SweetFactory-iOS-unsigned.zip` — локальный неподписанный iOS-продукт. `Delivery/SweetFactory-Simulator.zip` — сборка для Apple Silicon Simulator. SHA-256 находятся в `Delivery/checksums.json`. Полные логи, xcresult и доказательства остаются в `QA/`; промежуточные сборки — в `Build/` и не входят в архив исходников.

## Ограничения окружения

Полный обмен CloudKit между двумя устройствами, выдача App Group/CloudKit/Push entitlement и установка на физическое устройство требуют выбранной команды разработчика и provisioning. Это не было выполнено или выдано за проверенный результат. В симуляторе iCloud честно сообщает о необходимости подписанной сборки. Полная визуальная приёмка системной галереи и Lock Screen виджетов не выполнена: первый прогон пропустил галерею из-за недоступного системного контрола; повторный прогон остановлен в очереди. Игровая логика от CloudKit и разрешения уведомлений не зависит.

Публикация, App Store Connect, платные операции и собственный сервер отсутствуют. Первичная документация Apple и технические решения: `QA/APPLE-SERVICES.md`. Промпт иконки: `QA/ICON.md`. Локализованная метаинформация: `STORE-METADATA.json`.
