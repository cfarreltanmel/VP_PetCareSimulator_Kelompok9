## ADR-1: Project tree architecture

Author: Christian Farrel Tanmel

**Context:** Project tree architecture is being decided.
**Decision:** We selected MVVM Feature-first architecture, which separate app directories by features.
**Rationale:** We decided to use Feature-first because the SRS module separate member's job by features (pets & time, shop & wallet, expeditions & achievements) not by layers.
**Rejected alternative:** We did not use Layer-first because as said, the SRS module separate member's job by features.
**Consequences:** For the team workflow, it is cleaner and more efficient to use Feature-first. It also helps the team to navigate between the app directories, for example something related to pets broke. So the we only need to go inside pets directory and ignore other directories to fix the problem.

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