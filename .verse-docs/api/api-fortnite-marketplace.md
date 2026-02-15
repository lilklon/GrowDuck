# /Fortnite.com/Marketplace - Marketplace / Commerce Module

**Import:** `using { /Fortnite.com/Marketplace }`

This module enables commerce functionality for selling entitlements to players through offers.

## Classes

### `entitlement`
An entitlement tracked by the commerce system.

**Constraints:**
- Players may own only one non-consumable entitlement
- Players may own up to `MaxCount` of consumable entitlements
- Derived types must be concrete for purchase system compatibility
- Set `ConsequentialToGameplay` to true if it provides meaningful gameplay advantage

### `offer`
Base class for selling entitlements. See `entitlement_offer` and `bundle_offer`.

### `entitlement_offer`
Allows purchasing a single `entitlement`.

### `bundle_offer`
Bundles multiple `offer` instances into one purchasable package.

### `price_vbucks`
Pricing structure using V-Bucks currency.

### `price_dimension`
Pricing dimension configuration.

### `offer_interactable_component`
Component for making offers interactive.

### `entitlement_change(t)`
Represents entitlements with changed quantities (from moderation, refunds, commerce operations).

---

## Functions

| Function | Description |
|----------|-------------|
| `MakePriceVBucks(Amount:int):price_vbucks` | Create V-Bucks pricing |
| `GetPriceVBucks(Offer:offer):price_vbucks` | Get V-Bucks pricing info |
| `BuyOffer(Player:player, Offer:offer)<suspends><decides>:logic` | Show purchase UI; returns true if purchased |
| `GrantEntitlement(Player:player, Entitlement:entitlement):void` | Grant entitlement directly (no disclosure gating) |
| `GetPurchasedEntitlements(Player:player):[]entitlement_change` | Get all entitlements with quantities |
| `GetEntitlementsChangedEvent():subscribable(entitlement_change)` | Listen for entitlement changes |
| `ConsumeEntitlement(Player:player, Entitlement:entitlement, Count:int)<decides>:void` | Consume consumable entitlement; fails if non-consumable or insufficient |
| `ShowOffersDialog(Player:player, Offers:[]offer):void` | Show Epic storefront with offers |
| `RestrictPaidRandomItems(Player:player)<decides>:void` | Check if paid random items restricted |
| `RestrictDirectPromptsToPurchase(Player:player)<decides>:void` | Check if purchase prompts restricted |
