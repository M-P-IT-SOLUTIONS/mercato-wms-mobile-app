# Backend: moduł Open Mercato `mobile_sync`

Moduł synchronizacji mobilnej: `POST /api/mobile_sync/push` i `GET /api/mobile_sync/pull`. Typy encji:

| Obszar | `entityType` | Kierunek |
|---|---|---|
| CRM (PoC) | `customers.comment`, `customers.customer` | push + pull / tylko pull |
| WMS, dane i historia | `wms.warehouse`, `wms.zone`, `wms.location`, `wms.sku`, `wms.lot`, `wms.balance`, `wms.reservation`, `wms.movement` | tylko pull |
| WMS, stany operacyjne | `wms.putaway_task` (`assign` `start` `complete` `cancel`), `wms.receiving_line` (`receive`), `wms.asn` (`close`) | pull + push akcji |
| WMS, operacje magazynowe | `wms.stock_op` (`move` `adjust` `cycle_count` `receive`) | tylko push (`create`) |

Kontrakty: [`docs/sync-contract.md`](../docs/sync-contract.md) (ogólny) i [`docs/wms-sync-contract.md`](../docs/wms-sync-contract.md) (WMS: pola, akcje, kody błędów). Opis i ograniczenia ogólne: [`docs/research-open-mercato.md`](../docs/research-open-mercato.md) §11–§14.

| Ścieżka | Co to jest |
|---|---|
| `mobile_sync/` | moduł do aplikacji OM (`src/modules/mobile_sync`) |
| `mobile_sync/lib/push.ts`, `pull.ts` | rdzeń (idempotencja `opId`, mapowanie ID, blokady, wersje, kursor, tombstony, mapowanie błędów komend OM) |
| `mobile_sync/lib/features.ts` | kontrola uprawnień OM w rdzeniu (trasy wymagają tylko uwierzytelnienia) |
| `mobile_sync/lib/adapters/customer*.ts` | adaptery CRM |
| `mobile_sync/lib/adapters/wms/` | adaptery WMS: `readOnly.ts` (dane referencyjne), `operational.ts` (zadania odkładania, linie przyjęć, ASN), `stockOp.ts` (operacje magazynowe), `shared.ts` (fabryka adaptera tylko do odczytu, kursor, konwersja liczb) |
| `mobile_sync/migrations/` | tabele modułu: operacje (`opId`), mapowanie ID, tombstony, `mobile_sync_stock_ops` (rekordy `wms.stock_op`) |
| `scripts/om-live-check.mjs` | testy standardowego API OM (logowanie, `409`, równoczesne edycje, usuwanie) |
| `scripts/mobile-sync-push-check.mjs` | testy `POST /api/mobile_sync/push` dla `customers.comment` (10 scenariuszy) |
| `scripts/mobile-sync-pull-check.mjs` | testy `GET /api/mobile_sync/pull` (stronicowanie, zmiany, usunięcia) |
| `scripts/mobile-sync-wms-check.mjs` | testy WMS: pull wszystkich typów, kursor, przyjęcia, ruchy, korekty, inwentaryzacja, odkładanie, przyjęcie linii ASN, zamknięcie ASN, uprawnienia (72 asercje) |

## Jak działają zapisy WMS

Encje WMS to stany zmieniane komendami, a nie formularze. `update` niesie `payload.action`, a adapter wywołuje komendę OM przez `commandBus` (`wms.putaway-tasks.*`, `wms.asns.receive-line`, `wms.asns.close`). `wms.stock_op` to `create` operacji jednorazowej: UUID klienta jest `referenceId` w OM, więc ponowienie jest idempotentne także biznesowo. Komendy OM same egzekwują uprawnienia `wms.*`, a `performedBy`, `referenceId`, `idempotencyKey` (= `opId`) i `performedAt` ustawia serwer. Błędy komend (409 `insufficient_stock` itd.) są tłumaczone na wyniki z kontraktu (`rejected` / `BUSINESS_RULE`, `conflict` / `STATE_CONFLICT`).

## Uruchomienie w lokalnej aplikacji OM

1. Aplikacja OM z modułem `wms` (domyślnie włączony w presecie `classic`; w innych: `module enable wms`) i `yarn setup` (Postgres z `DATABASE_URL` w `.env`).
2. Skopiuj `mobile_sync/` do `src/modules/mobile_sync/` (w repozytorium OM: `apps/mercato/src/modules/mobile_sync/`).
3. W `src/modules.ts` dopisz `{ id: 'mobile_sync', from: '@app' }` do `enabledModules`.
4. `yarn generate`, `yarn db:migrate`, potem restart `yarn dev`.
5. Testy (Node 24, konta demo `admin@acme.com` i `employee@acme.com`, hasło `secret`):
   ```
   node scripts/mobile-sync-push-check.mjs http://localhost:3000
   node scripts/mobile-sync-pull-check.mjs http://localhost:3000
   node scripts/mobile-sync-wms-check.mjs  http://localhost:3000
   ```
   Skrypt WMS sam zakłada magazyn `MSYNC` z trzema lokalizacjami (przez standardowe API OM) i można go uruchamiać wielokrotnie.

## Znane ograniczenia

- Odczyt pomija odszyfrowanie pól (jak w PoC): działa, dopóki szyfrowanie pól OM jest wyłączone. Dotyczy to też notatek ASN. Pola `customers.customer` w demo OM są już zaszyfrowane, więc `displayName` w pullu jest szyfrogramem.
- Komendy WMS otwierają własne transakcje, więc zapis biznesowy i wynik w `mobile_sync_operations` nie są jedną transakcją (kontrakt §6, ryzyko 2). Ponowienia chroni `opId` oraz idempotencja samych komend OM (`referenceId`, `targetReceivedQty`, klucze ruchów).
- `wms.movement` jest pobierany w całości (bez okna czasowego), a historia rośnie.
- Odmowa pull (`403 FORBIDDEN`) jest zaimplementowana, ale nie ma jej testu na żywo: konto `employee@acme.com` ma `wms.view`. Odmowa push (`FORBIDDEN`) jest przetestowana (`employee` bez `wms.adjust_inventory`).
- Tworzenie i edycja magazynów, stref, lokalizacji, profili, ASN i rezerwacji jest poza zakresem telefonu (panel webowy).
