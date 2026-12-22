# WMS Mobile

Mobilna wersja modułu WMS Open Mercato (Flutter 3.41.9), która **działa offline** i synchronizuje się z serwerem przez moduł `mobile_sync`.

```
wms_mobile/
├── lib/                       aplikacja (UI, logowanie, kompozycja usług)
├── packages/om_offline_sync/  silnik offline: Drift/SQLite, outbox, SyncEngine, SyncScheduler, obsługa WMS
└── docs/                      kontrakty: sync-contract.md (ogólny), wms-sync-contract.md (WMS), wms-tasks-contract.md (zadania operatorskie)
```

Serwer (moduł `mobile_sync` z adapterami WMS) jest w osobnym repozytorium: `M-P-IT-SOLUTIONS/mercato-mobile-sync` (gałąź `feat/wms-adapters`).

## Co potrafi aplikacja

Odpowiada ekranom web modułu WMS (`/backend/wms`), w układzie mobilnym:

| Ekran | Działanie offline |
|---|---|
| **Pulpit** | liczniki liczone lokalnie (dostawy, **moje zadania** i zadania czekające na kierownika — tylko zalogowanego użytkownika, niski stan, partie z kończącą się datą) |
| **Przyjęcia** (ASN) | lista awizo, pozycje, przyjęcie ilości (QC OK/odrzucone, partia, numery seryjne, lokalizacja), zamknięcie awizo, skan towaru |
| **Zadania** | wspólna kolejka operatora: zadania odkładania (`wms.putaway_task`) i zadania uniwersalne (`wms.task`: przyjęcie dostawy, kontrola jakości, kompletacja, pakowanie, załadunek, przesunięcie) przypisane do zalogowanego użytkownika; priorytet rosnąco (mniejszy = pilniejszy), potem data utworzenia; zakładki Aktywne / Wymagają uwagi (zablokowane, czekające na zatwierdzenie) / Historia; prowadzone ekrany wykonania, zgłaszanie problemów, podpis odręczny. Szczegóły niżej |
| **Zapasy** | stany po SKU i lokalizacjach, przesunięcie, korekta, inwentaryzacja, przyjęcie towaru; skan kodu |
| **Więcej** | historia ruchów, partie i terminy, rezerwacje, lokalizacje, synchronizacja, ustawienia |

### Jak działa offline

* Ekrany czytają **tylko lokalną bazę** (Drift). Brak sieci nic nie zmienia dla użytkownika.
* Każda akcja zapisuje się lokalnie i trafia do kolejki (outbox) jako **komenda** (`start`, `complete`, `receive`, `close`, `move`…), a nie jako migawka rekordu. Komendy nie są scalane — kolejność ma znaczenie.
* Stany magazynowe nigdy nie są zmieniane lokalnie. Nakładka (`StockOverlay`) dolicza do ostatnich stanów z serwera operacje czekające w kolejce; po odrzuceniu operacji nakładka znika i widać stan serwera.
* Przyjęcie linii wysyła **absolutną sumę** (`targetReceivedQty`), więc powtórzenie żądania jest bezpieczne.
* Skan kodu (lokalizacja, SKU/EAN, partia) jest rozwiązywany lokalnie z cache.
* Konflikty (stan na serwerze zmienił się) nie nadpisują niczego: użytkownik wybiera „Wyślij moją akcję ponownie” (z nową wersją bazową) albo „Weź stan z serwera”. Odrzucone operacje mają „Ponów” i „Odrzuć zmiany”.

### Zadania uniwersalne (`wms.task`)

Kontrakt: `docs/wms-tasks-contract.md` (jedyne źródło prawdy; reguły biznesowe w `packages/om_offline_sync/lib/src/wms/wms_task_rules.dart`, wspólne dla aplikacji i `FakeWmsServer`). Kierownik tworzy i przypisuje zadania w panelu webowym; operator je tylko wykonuje.

Każde zadanie ma ten sam szkielet: **instrukcja → kroki → podsumowanie → „Zakończ”**, a w trakcie zawsze przycisk **„Zgłoś problem”** (kody: brak towaru, błędna lokalizacja, towar uszkodzony, nie mogę wykonać, inny + opis) → zadanie dostaje status `blocked` do decyzji kierownika; wpisane dane zostają i po ponownym otwarciu można kontynuować.

| Typ | Kroki operatora |
|---|---|
| **Przyjęcie dostawy** | dane transportu (kierowca, numer rejestracyjny, naczepa, plomba + jej stan, numer CMR/WZ, liczba palet) → uwagi (uszkodzenie / niedobór / nadwyżka) → podpisy odbiorcy i kierowcy albo **odmowa kierowcy z powodem** → podsumowanie |
| **Kontrola jakości** | pozycje awizo: skan towaru, policzona ilość, ocena zgodna / odrzucona + powód → towary spoza awizo → podsumowanie rozbieżności |
| **Kompletacja** | kolejka pozycji: skan lokalizacji → skan towaru → ilość; niedobór wymaga powodu |
| **Pakowanie** | tworzenie paczek (numer **SSCC-18** generowany lokalnie, suma kontrolna GS1 mod 10), skan towarów do paczki, typ i waga, kontrola że wszystko co zebrano jest spakowane |
| **Załadunek** | skan SSCC każdej paczki (lista załadowane / brakujące), dane transportu i plomba, lista dokumentów, podpis kierowcy (opcjonalnie ładującego) |
| **Przesunięcie** | źródło → towar i ilość (albo kod palety — cała paleta) → cel |

Po „Zakończ” ekran wyniku pokazuje stan: **Oczekuje na synchronizację** (offline), **Czeka na zatwierdzenie kierownika** (z powodem: uszkodzenie, naruszona plomba, odmowa podpisu, rozbieżność, niedobór, wysyłka częściowa…), **Zakończone** (z ruchami magazynowymi/skutkami), **Zablokowane** (zgłoszony problem), **Anulowane**, a po odrzuceniu przez kierownika baner z jego komentarzem i poprzednimi wpisami do poprawy (podpisy trzeba złożyć ponownie — serwer nie zwraca kreskowań).

**Podpis odręczny** (`lib/features/tasks/signature_pad.dart`): własny `CustomPainter` + `GestureDetector`, bez nowych paczek. Punkty są liczbami całkowitymi 0–1000 × 0–400, z limitami kontraktu (≤ 40 kreskowań, ≤ 4000 punktów, ≤ 64 KB); „Wyczyść”, podgląd po zapisaniu, imię i nazwisko. Odmowa podpisu = powód zamiast kreskowań.

Numery SSCC: prefiks firmy GS1 (7 cyfr) ustawia się `--dart-define=SSCC_COMPANY_PREFIX=...` (domyślnie placeholder `0000000`); numer seryjny (9 cyfr) jest losowy, unikalność w obrębie zadania sprawdza aplikacja, globalną serwer.

Offline: `start`, `complete` (z `result`) i `report_exception` trafiają do outboxu jak komendy odkładania; status lokalny jest przewidywany tymi samymi regułami co serwer (`awaiting_approval` przy rozbieżności, inaczej `done`), a odrzucenia serwera (`VALIDATION_ERROR`, `BUSINESS_RULE`, `FORBIDDEN`, `STATE_CONFLICT`) pokazują się jako błąd operacji. Rozpoczęty, niedokończony przebieg jest zapisywany lokalnie (`localDraft`, tylko na urządzeniu).

### Odkładanie: terminal operatora

1. Towar trafia do strefy buforowej (przyjęcie), serwer tworzy zadanie odkładania; **kierownik przypisuje je w panelu webowym** (operator nie może: `assign` i `cancel` dają `FORBIDDEN`).
2. Po synchronizacji zadanie jest na liście „Zadania” (`assignedTo` = id zalogowanego użytkownika; sortowanie: priorytet rosnąco, potem czas utworzenia).
3. „Rozpocznij” (komenda `start`, w kolejce offline), potem kolejne kroki skanowania sprawdzane lokalnie względem `wms.sku` (kod kreskowy lub SKU) i `wms.location` (kod): towar, lokalizacja źródłowa, lokalizacja docelowa (gdy zadanie ma cel, musi się zgadzać; bez celu: dowolna aktywna lokalizacja tego magazynu, nie strefa buforowa ani rampa), ilość (domyślnie pełna, nie więcej niż w zadaniu).
4. „Zakończ” kolejkuje jedną komendę `complete` (`confirmedQuantity`, `targetLocationId`, `performedAt`). Ponowne naciśnięcie nic nie wysyła (lokalny status `done` + przycisk wyłączony; serwer jest dodatkowo idempotentny po `opId`).
5. Ekran pokazuje „Oczekuje na synchronizację”, po wysyłce „Zakończone” z sekcją „Wynik” (skrócone id ruchu `resultMovementId`, czas `completedAt`) albo błąd operacji (np. `FORBIDDEN`, konflikt stanu).

Czytniki sprzętowe działają jak klawiatura (pole z autofocusem, Enter zatwierdza); kamera jest dodatkowym przyciskiem. W trybie demo konto to operator `demo-user` z kilkoma przypisanymi zadaniami odkładania i **po jednym zadaniu każdego typu** (przyjęcie PRZ/0412, kontrola KJ/0415, kompletacja KOMP/1001, pakowanie PAK/1001, załadunek WYS/1001, przesunięcie MM/0007), a nowe zadania (odkładanie, kontrola jakości po przyjęciu, pakowanie po kompletacji) przypisują się mu automatycznie (nie ma kierownika).

### Kiedy następuje synchronizacja

1. po zalogowaniu / starcie aplikacji,
2. gdy wraca połączenie z siecią,
3. po każdej lokalnej zmianie (z opóźnieniem 800 ms — scala serię akcji),
4. po powrocie aplikacji z tła,
5. co 60 s podczas pracy,
6. ręcznie („Synchronizuj teraz”),
7. z wykładniczym ponawianiem po błędach serwera/sieci.

Cykl: najpierw `push` kolejki (FIFO, per rekord), potem `pull` zmian (kursor na typ encji).

## Uruchomienie

```bash
flutter pub get
flutter run --dart-define=OM_BASE_URL=http://10.0.2.2:3000   # emulator Androida
```

`10.0.2.2` to komputer z emulatora Androida; na telefonie wpisz adres komputera w sieci. Adres można też wpisać na ekranie logowania. **Tryb demo** („Wypróbuj na danych demo”) działa bez serwera, na przykładowym magazynie.

Logowanie: `POST /api/auth/login` (formularz), odświeżanie: `POST /api/auth/session/refresh`. Konto z MFA nie jest obsługiwane. Tokeny są w `flutter_secure_storage`. Po wygaśnięciu sesji zmiany z kolejki zostają i wysyłają się po ponownym zalogowaniu na to samo konto; zalogowanie innego konta czyści lokalną kopię.

## Serwer

Moduł `mobile_sync` (z adapterami WMS) jest w repozytorium `M-P-IT-SOLUTIONS/mercato-mobile-sync`. Instalacja w aplikacji Open Mercato (potrzebne `gh auth login`):

```bash
npx create-mercato-module link M-P-IT-SOLUTIONS/mercato-mobile-sync
yarn db:migrate
yarn mercato auth sync-role-acls   # nadaje mobile_sync.sync istniejącym rolom
```

Bez narzędzia: skopiuj `src/modules/mobile_sync` do `apps/mercato/src/modules/`, dopisz `{ id: 'mobile_sync', from: '@app' }` do `modules.ts`, potem `yarn generate`, `yarn db:migrate`, `yarn mercato auth sync-role-acls`. Moduł `wms` musi być włączony. Szczegóły i kontrakt WMS: README i `docs/wms-sync-contract.md` w tamtym repozytorium. Konta demo: `admin@acme.com` / `secret`.

## Testy

```bash
flutter test                                  # aplikacja: logowanie, usługi, offline w całej zmianie, smoke UI,
                                              # walidatory skanów, podpis, ekrany zadań (wszystkie typy)
cd packages/om_offline_sync && dart test      # silnik: scenariusze WMS na FakeWmsServer + testy bazowe
node test/live/mobile-sync-wms-check.mjs http://localhost:3000   # serwer, w repo mercato-mobile-sync (żywy OM)
OM_LIVE_URL=http://localhost:3000 dart test test/live_om_test.dart           # klient Flutter ↔ żywy OM (w packages/om_offline_sync)
OM_LIVE_URL=http://localhost:3000 dart test test/live_om_tasks_test.dart     # zadania wms.task ↔ żywy OM (konta operator/supervisor/admin, magazyn MSYNC-TASKS)
```

## Ograniczenia

* Skaner kamerą (`mobile_scanner`) — nie działa w Windows/web; na desktopie wpisz kod ręcznie.
* Brak MFA, brak push-notyfikacji o nowych zadaniach (nowe dane przychodzą przy synchronizacji).
* Zadania uniwersalne: ekrany wykonania przetestowane na `FakeWmsServer` dla wszystkich typów, a na żywym OM tylko przepływ przesunięcia (start/complete/wyjątek/odrzucenie/zatwierdzenie) i pull; pozostałe typy zależą od zgodności `result` z backendem.
* Zadania przypisane do kogoś innego (które OM też wysyła w pull) nie są pokazywane ani liczone; operator nie może ich przejąć.
* Podpisy: serwer nie zwraca kreskowań, więc podgląd podpisu istnieje tylko na urządzeniu, które go złożyło (przed wysłaniem).
* `wms.movement` pobierany w całości (bez okna czasowego).
* Budowanie na Androida wymaga zaakceptowania licencji SDK (`flutter doctor --android-licenses`).
