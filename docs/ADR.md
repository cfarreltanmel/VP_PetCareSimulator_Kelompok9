## ADR-1: Project tree architecture

Author: Christian Farrel Tanmel

**Context:** Under SRS §2.4 and `NFR-ARS-01`–`NFR-ARS-06`, the project is split across three feature owners (Module A: Pets & Time, Module B: Shop & Wallet, Module C: Expeditions & Achievements) plus shared app infrastructure, so the repository layout needed clear boundaries that support parallel work and clean MVVM separation.
**Decision:** We selected an MVVM feature-first directory layout under `lib/features/` (`pets/`, `time/`, `shop/`, `wallet/`, `expeditions/`, `achievements/`), each split into `data/`, `domain/`, and `presentation/`, alongside shared cross-feature code in `lib/core/` (`di/`, `navigation/`, `storage/`, `theme/`, `widgets/`).
**Rationale:** Following the *Flutter Guide to App Architecture* (unidirectional data flow across Data, Domain, and UI layers) and *Orlova, Kadah & Blasco, Flutter Design Patterns and Best Practices (Packt, 2024), Chapters 6–7* (separating feature boundaries and presentation logic from domain and data layers), grouping code by feature keeps each member's data sources, repositories, use cases, ViewModels, and views cohesive while isolating shared wiring in `AppDependencies` (`lib/core/di/dependencies.dart`).
**Rejected alternative:** We rejected a top-level layer-first layout (`lib/data/`, `lib/domain/`, `lib/presentation/`), because all three members would constantly edit the same directories and merge across unrelated features.
**Consequences:** Team members can work independently inside their own feature folders and locate bugs quickly (for example, opening `lib/features/pets/` for pet issues), at the cost of coordinating shared abstractions and wiring in `lib/core/`.

## ADR-2: Cross-module contract for inventory and wallet

Author: Evelyn Tjandinegara

**Context:**
Member 1's `FeedPetUseCase` needs to read and reduce the inventory. Member 3's `ClaimRewardUseCase` needs to add items and coins. `AchievementTracker` (Member 3) also needs to hear about transactions. According to NFR-ARS-05 and NFR-ARS-06, repositories must not know about each other, and each module may only depend on abstract classes from other modules. We own the inventory and wallet data (NFR-ARS-07), so we're the ones who define what other modules can call.
**Decision:**
We agree on the following contracts before anyone writes the implementation. Names, parameters, and return types are fixed. Nobody changes them on their own. If one has to change, all three of us agree on it and we write a new ADR that revises this one.
- `InventoryRepository` (`features/shop/domain/repositories/inventory_repository.dart`)
  - `Stream<List<InventoryEntry>> watchInventory()`
  - `Future<int> quantityOf(String itemId)`
  - `Future<int> totalCount()`
  - `Future<void> add(String itemId, int quantity)`
  - `Future<void> remove(String itemId, int quantity)`
- `WalletRepository` (`features/wallet/domain/repositories/wallet_repository.dart`)
  - `Stream<int> watchBalance()`
  - `Stream<List<Transaction>> watchTransactions()`
  - `Future<void> record(Transaction transaction)`
Inside each method, the owner can change whatever they want. Only the outside shape is locked.
**Rationale:**
If other modules depend on abstract classes, they can be tested with fake repositories (NFR-TST-01) without touching `StorageService` or `ShopService`. This is the dependency inversion idea: the high-level code depends on the contract, not on the storage details.
**Rejected alternative:**
Modules A and C import `InventoryRepositoryImpl` directly. We rejected this because it breaks NFR-ARS-06, and any internal change in our implementation would break their code too.
**Consequences:**
- Good: Members 1 and 3 can write use-cases and tests in parallel using fakes, before our implementation is finished.
- Good: If we swap `shared_preferences` for SQLite later, only the implementation file changes. Our code stays the same.
- Good: The abstract class works as a clear list of what our module offers, which makes reviews and the defense easier.
- Bad: We have to agree on the contract up front, and that takes time at the start.
- Bad: Changing a method name later needs all three of us, a new ADR, and edits in several files, so early design mistakes stick around.
- Bad: The compiler won't stop someone from importing the implementation directly. We rely on discipline and code review to enforce NFR-ARS-06.

## ADR-3: Local validation before the server call in `BuyItemUseCase`

Author: Evelyn Tjandinegara

**Context:** Buying an item (FR-TKO-03) involves three parts: the coin balance (`WalletRepository`), the inventory (`InventoryRepository`), and the shop server (`ShopRepository` → `ShopService`). The SRS sets a fixed check order: (1) "Bola maksimal 1", (2) "Koin tidak cukup", (3) "Tas penuh", and only then (4) the server call. Rejections (1) to (3) must not contact the server. On a server failure, coins, inventory, and history must not change (TC-13). The purchase also has to be protected from double submission (FR-TKO-08, TC-26). Because `BuyItemUseCase` coordinates three repositories, this logic cannot live in any one repository (NFR-ARS-05).
**Decision:** We implement the purchase in `BuyItemUseCase` with the following steps, in this order:
1. Check the Bola rule using `InventoryRepository.quantityOf`.
2. Calculate the price with `PricingRules.priceAt(item, hour)`, then check the balance with `WalletRepository.balance()`.
3. Check capacity with `InventoryRepository.totalCount()` against `PricingRules.maxInventorySlots`.
4. Call `ShopRepository.purchase(itemId, quantity)`. Any exception is converted to `ShopException('Toko sedang sibuk, coba lagi')`.
5. Only after the server succeeds, call `WalletRepository.record(...)` with a negative transaction, then `InventoryRepository.add(...)`.
Rejections are thrown as `ShopException` with the exact message from the SRS, so the ViewModel can show them as SnackBars without handling raw exceptions (NFR-ARS-09).
**Rationale:**
- The SRS defines the order explicitly. Local checks are cheap and deterministic, while the server call is slow (1 second) and can fail. Checking locally first avoids unnecessary waiting and failures.
- The order is testable. TC-12 and TC-14 assert `purchaseCalls == 0`, which proves the server was never contacted.
- Recording the transaction only after a successful server response keeps the balance equal to `100 + sum(transactions)` (FR-TKO-06) even when the server fails (TC-13).
- The Flutter architecture guide describes the domain layer as the place for business rules that coordinate data sources, which is why this logic sits in a use case and not in the ViewModel or a repository.
**Rejected alternative:** Call the server first, then validate the result. This was rejected because it violates FR-TKO-03, makes rejected purchases slow, and makes TC-12 fail, since the server would be contacted even when the bag is full. It would also require refunding or rolling back a purchase the server already accepted.
**Consequences:**
- Easier: rejection rules are unit-testable with fake repositories and no waiting. Adding or changing a rule means changing one use case and one line in `PricingRules`.
- Harder: the check (1) to (3) and the actual change are not atomic. A balance or capacity read can change between the check and the write. Because we run one purchase at a time (the ViewModel disables the Buy button while a request is running, FR-TKO-08), this window is small, but it still exists.
- Known limitation: `WalletRepository.record` and `InventoryRepository.add` are two separate writes. If the app closes or `add` fails after `record` succeeds, the player loses coins without receiving the item. We accept this for this project and record it as a known limitation. A possible fix is a single repository method that writes both, but that would couple the wallet and inventory owners and break NFR-ARS-05, so we do not adopt it now.
- Follow-up: once `GameClockRepository` (Module A) exists, the ViewModel will read the hour and pass it in, replacing the current `hour` parameter.

## ADR-4: Per-day medicine limit tracked in a separate DailyPurchaseRepository

Author: Evelyn Tjandinegara 

**Context:** TW-07 limits Obat to 2 units per day. The count must survive app restarts (NFR-DAT-01). The day is defined by SRS section 1.3 (Day n = Hour 24(n-1) to 24n-1).
**Decision:** A new contract `DailyPurchaseRepository` stores the number of units bought per item per day. `BuyItemUseCase` checks it after the Bola rule and before the balance check, and records it only after the server succeeds. The day is computed with `PricingRules.dayOf(hour)`, the same function used for TW-08.
**Rationale:** The shop server does not track player history, so this data belongs to the local store, not `ShopRepository`. Using one day function for both TW-07 and TW-08 keeps the two rules consistent.
**Rejected alternative:** Store the count inside `ShopRepository`. Rejected because it mixes server calls with local storage, which makes the server contract harder to fake.
**Consequences:** Adds one contract and one fake. The check order (after Bola, before coins) is our interpretation, since SRS does not specify it. The limit is per unit, so buying 3 Obat at once is rejected even if none were bought before.

## ADR-5: Module A inter-module contracts and hour-by-hour simulation in AdvanceTimeUseCase

Author: Christian Farrel Tanmel

**Context:** Time progression (`FR-WKT-02`, supporting +1, +4, and +8 hour jumps) and pet state updates touch multiple features simultaneously: Module A's clock and pets, Module B's wallet/inventory state, and Module C's active expeditions and achievement checks. Under `NFR-ARS-01`–`NFR-ARS-06`, Module A must not couple directly to concrete data implementations owned by Modules B and C.
**Decision:** Expose Module A state strictly through abstract repository interfaces—`GameClockRepository` (`currentHour`, `currentDay`, `watchHour()`, `incrementHour()`, implemented by `GameClockRepositoryImpl`) and `PetRepository` (`pets`, `hasInitializedFirstPet`, `watchPets()`, `findById()`, `hasPetNamed()`, `addPet()`, `updatePet()`, `updateAllPets()`, `removePet()`, implemented by `PetRepositoryImpl`)—and implement multi-hour jumps inside `AdvanceTimeUseCase` as an hour-by-hour simulation loop using domain rules (`TimeRules`, `PetRules`) and abstract inter-module contracts (`ExpeditionRepository`, `AchievementTracker`).
**Rationale:** Per the *Flutter Guide to App Architecture* (domain use cases coordinating multiple repositories behind interfaces, with a single source of truth in repositories) and *Orlova, Kadah & Blasco, Flutter Design Patterns and Best Practices (Packt, 2024), Chapters 6–7* (dependency inversion and domain-layer encapsulation), stepping one hour per iteration preserves exact intermediate threshold transitions (such as expedition completion hours, market-day `TW-08` day boundaries, and hunger/happiness/energy decay) without duplicating logic across +1/+4/+8 buttons.
**Rejected alternative:** Calculate a closed-form jump (`hours * delta`) directly inside `PetViewModel` or call concrete `ExpeditionService`/`StorageService` instances from the UI. Rejected because multi-hour jumps can cross expedition completion, day rollovers, and stat thresholds (`0..100` clamping) mid-jump, and concrete coupling would break independent module testing.
**Consequences:** Other modules (such as Shop's market-day check and Expeditions' start/claim checks) depend only on `GameClockRepository` and `PetRepository` contracts and can substitute fakes in unit tests. Cross-module side effects remain cleanly sequenced in `AdvanceTimeUseCase` and wired in `AppDependencies`.

## ADR-6: Derived pet state and shared MainShellViewModel for app shell navigation

Author: Christian Farrel Tanmel

**Context:** `Pet` displays computed `status` and `stage` derived from its stats (`hunger`, `happiness`, `energy`) and age (`NFR-ARS-08`), and the top-level app shell must coordinate first-pet onboarding (`FirstNameScreen`) vs. the 4-tab `NavigationBar` (`MainShellScreen`) plus the shared `AppStatusAppBar` across all three modules.
**Decision:** Compute `status` and `stage` as derived getters on the immutable `Pet` domain entity (updated via `copyWith` with stats clamped to `0..100`) instead of storing mutable status/stage fields, and centralize shell readiness and tab coordination in `MainShellViewModel` watching `PetRepository` and `GameClockRepository`.
**Rationale:** Following the *Flutter Guide to App Architecture* (single source of truth, immutable state models, and keeping ViewModels reactive without business rules leaking into widgets) and *Orlova, Kadah & Blasco, Flutter Design Patterns and Best Practices (Packt, 2024), Chapters 6–7* (separating presentation state from domain invariants), derived getters make stale `status`/`stage` combinations impossible, while `MainShellViewModel` keeps onboarding gating (`hasInitializedFirstPet`), active tab switching, and clock updates out of `MainShellScreen` widget code.
**Rejected alternative:** Store `status` and `stage` separately in persistence and `Pet.copyWith`, or manage repository listeners and tab/onboarding state inside a stateful `MainShellScreen` widget. Rejected because stored derived fields drift out of sync with stats/age (`NFR-ARS-08`) and direct repository access in widgets violates MVVM separation.
**Consequences:** Persisting and updating pets through `FeedPetUseCase`, `PlayPetUseCase`, `SleepPetUseCase`, `AdoptPetUseCase`, and `AdvanceTimeUseCase` automatically keeps `status` and `stage` consistent, and `MainShellScreen` stays a thin UI shell bound to `MainShellViewModel`.

## ADR-7: ClaimRewardUseCase Uses a Static Base-Price Table, Not the Shop Catalog

Author: Dayrren Adriel Sujaya

**Context:** FR-EKS-05 requires that a failed claim leaves the reward
pending, that a reward cannot be claimed twice (TC-19), and that a full
bag (10 items) replaces the item with coins worth 50% of its price,
rounded down (TC-20). Item prices exist only in `ShopService.fetchCatalog()`
(SVC-01), which takes 1 second and fails 10% of the time by default.
`ExpeditionService.claimReward` draws a new random reward on every call.
NFR-UX-01 requires the Claim button to be disabled while the request runs.

**Decision:** `ExpeditionRules.rewardItemBasePrice` holds the base prices
of the three items an expedition can drop (`biskuit` 10, `ikan` 25,
`obat` 40). `ClaimRewardUseCase` has no dependency on `ShopRepository`.
The sequence is:

1. Call `ExpeditionRepository.claimRewardFromServer`. A failure throws
   `RewardFailedException` and nothing has changed.
2. Read `InventoryRepository.totalCount()` and compute the refund with
   `ExpeditionRules.fullBagRefund(basePriceOf(itemId))` before any state
   is modified.
3. Record the base coins ("Hadiah ekspedisi <destination>").
4. Add the item to the bag, or record the replacement coins
   ("Hadiah (tas penuh)") if the bag is full.
5. Call `markRewardClaimed` last, then
   `AchievementTracker.onExpeditionRewardClaimed()`.
Double taps are blocked by the `_inFlight` set in the use case and by
`_claiming` in `ExpeditionViewModel`.

**Rationale:** The Flutter architecture guide puts logic that spans more
than one repository in a use case, and NFR-ARS-05 forbids repositories
from knowing each other. Claiming a reward does not need the Shop, so it
should not depend on the Shop server. A failure or delay in `ShopService`
must not affect an expedition claim. NFR-ARS-10 is kept by defining the
prices and the 50% rule in `ExpeditionRules`, one place within Module C.

**Rejected alternative:** Calling `ShopRepository.fetchCatalog()` before
`claimRewardFromServer` whenever the bag is full. It avoids duplicated
prices, but it adds 1 second and a 10% chance of failure to a path that
has nothing to do with the Shop. With `ShopService(failureRate: 1.0)` and
`ExpeditionService(failureRate: 0)`, a TC-20 claim would fail because of
the wrong service.

**Consequences:** Prices exist in two places (`ShopService` and
`ExpeditionRules`), so a price change in the service does not propagate
automatically. The risk is low because services are copied as-is (SRS 2.3).
An item id outside the table throws `StateError`, which makes a data bug
visible instead of silently paying a wrong amount. If the app stops after
the coins are paid but before `markRewardClaimed`, the reward may be paid
twice rather than lost. If it stops after the server draw but before
payment, the reward stays pending and a retry draws again. The full-bag
refund uses the base price, not a discounted one.


## ADR-8: Converting Service Maps into Domain Models Through a Mapper in the Data Layer

Author: Dayrren Adriel Sujaya

**Context:** §3.2 requires the repository to convert raw `Map` data from
the service into domain models before passing it to the upper layers.
NFR-ARS-09 requires service errors not to reach the View as raw
exceptions. NFR-ARS-05 requires the service to be stored as a private
field.

**Decision:** `DestinationMapper.fromMap` and `RewardMapper.fromMap` are
located in `data/mapper/` and are only used by `ExpeditionRepoImpl`. The
repository catches `Exception` from the service and throws the domain
exceptions `ExpeditionUnavailableException` or `RewardFailedException`,
after which `ExpeditionViewModel` converts them into messages in the
screen state. Models created from app logic (`Expedition`,
`PendingReward`) use `toJson/fromJson` for persistence (NFR-DAT-01),
rather than a mapper.

**Rationale:** Flutter guidelines place the service beneath the
repository, and the repository is responsible for translating raw data
into domain models, so the upper layers do not know the server data
format.

**Rejected alternative:** `factory Destination.fromMap` inside the
domain model. This was rejected because it would make the domain depend
on the `ExpeditionService` format, and changes to the service would
require editing the model.

**Consequences:** Only one file needs to be changed if the service
format changes. The trade-off is two additional files, and the
`PetStage` enum names must be exactly `remaja` and `dewasa` so that
`values.byName` does not throw an `ArgumentError`.


## ADR-9: Module C Messages and Rule Values Are Defined Once

Author: Dayrren Adriel Sujaya

**Context:** NFR-ARS-10 requires every number and rule (price, limit,
effect) to be defined once. Module C has the rejection messages from
FR-EKS-02, the 50% percentage for a full bag (FR-EKS-05), as well as the
rewards and thresholds for six achievements (FR-PCP-01).

**Decision:** `ExpeditionRules` stores all expedition messages and
`fullBagRefundPercent`. `AchievementRules` stores the IDs, names,
rewards, and thresholds (3 pets, balance of 300, 3 claims). Only
`AchievementRepositoryImpl` reads `AchievementRules.all`, while
`AchievementTrackerImpl` uses the ID and threshold constants.

**Rationale:** The *separation of concerns* principle and a single
source of truth for rules ensure that changing a rule only requires
modifying one line.

**Rejected alternative:** Placing message and number literals directly
in the use case and ViewModel. This was rejected because the same
message (for example, "Currently on an expedition") would be scattered
across the codebase and could easily become inconsistent.

**Consequences:** Changing rules becomes easy, but readers have to open
the rules file. The `loadFailed` and `noPetSelected` messages are not
from the SRS, so their contents can be changed freely.
