# Contextual Backpack visibility and recovered menu space

Saved to main development place **127176765363804**, **cloud version 485**, unpublished. Manual profile and default viewport restored; Play stopped; temporary review dispatcher removed. All four updated runtime sources match the workspace after line-ending normalization.

## Shared ownership

The existing `ModalBackpack` module is now instantiated once by ClientMain's shared modal lifecycle. The aggregate is the same state that drives the blocking scrim: Operations menus (Shop, collection, IQ, Settings, Sync, Hint, Skip and confirmations), Level Selector, blocking completion dialogs and Duo records. Incoming/outgoing Sync cards, active-session indicators, notifications, tutorial cards and level banners are excluded.

The owner reads the prior Backpack setting before suppressing it with supported client `StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,false)`. It restores that captured boolean, including false, rather than unconditionally enabling inventory. Reads/writes use protected calls; initialization failures retry. A 0.2s reconciliation loop handles CoreGui/respawn resets without using privileged CoreGui change signals. Restoration waits 0.2s after the final blocker disappears; opening another menu cancels that release, avoiding intermediate visibility during menu handoffs. Existing menu entrance/exit lifecycle and Back handlers remain authoritative.

Loading is a blocker until `ParallaxJoinFinished`, so a final menu close cannot reveal inventory through the splash/loading experience. An active native Roblox menu delays a pending restoration. The optional shared `ParallaxBackpackSuppressed` player attribute lets other client presentation owners retain suppression without competing direct setters. Existing source audit found no other Backpack setter in runtime code. A direct independent setter that requests false while this owner already holds false cannot be inferred from the CoreGui boolean alone; such an owner must use the shared suppression signal. This avoids claiming impossible detection of hidden-state ownership.

No Tool is removed, unequipped, reparented or replaced. No ownership, receipt, commerce, sphere, scoring, physics or native-control behavior changes.

## Responsive space

The dialog host previously always subtracted `min(136px, safeHeight×.30)` for native inventory. Blocking dialogs now use the full existing CoreUISafeInsets host; the exclusion remains for gameplay/non-blocking layout. HUDDock no longer reserves the inventory corridor during blocking panels. Existing safe-area insets, modal margins, content-driven height caps and active-session reservations remain. Permanent gameplay controls are not relocated.

In the tested phone landscape safe area **749×323**, a full Shop frame grows from **203px to 299px**, recovering **96px**, about **47%** more menu height. Up to **136px** is available on taller viewports, subject to each menu's content-driven cap. Widths remain responsive and retain current maxima rather than forcing menus to fill the screen. Product/sphere cards now choose compact horizontal presentation from the **actual scroll-content height (<280px)** rather than the overlay height. The recovered phone area shows full illustrations, status and primary actions instead of a clipped first row. Short dialogs still size to content.

## Verification

- **90 matrix cases** across desktop, phone landscape left/right, tablet, narrow viewport and console/gamepad simulation. Zero missing visible artwork and zero text-fit failures. Blocking menu cases hid inventory; four passive Sync cases per device left it visible. The six final-level Skip cases opened no menu (Skip is unavailable there), so inventory correctly remained visible. Eligible Level 4 Skip was tested separately and hid Backpack; all its images finished loading successfully.
- **Transition sampling:** 52 heartbeat samples across Shop, Collection, IQ, Settings, Sync, Hint and nested confirmation remained hidden, with no intermediate true samples. Closing the last menu restored inventory. Initially false remained false after close.
- **Equipment preservation:** three Tool instances retained their parents through transitions. Actual Speed Coil Equip was also exercised: the equipped Tool stayed on the character through Settings, confirmation and dismissal; inventory returned without changing Tool parents.
- **Death/respawn:** server-triggered character death with Shop open retained hidden inventory through respawn. Final dismissal restored it. The manager survives character replacement; its lifetime is the existing persistent HUD.
- **Loading:** observed Backpack hidden during the real join presentation, restored after readiness/reveal when no menu was open. Join duration **5.027s**.
- **Other suppression:** setting the shared suppression attribute kept inventory hidden after all menus closed, then removing it restored the captured state.
- **Gamepad:** native Button B dismissed eligible Skip and restored inventory. Existing close handlers and selection code are unchanged.
- **Owner checks:** three existing manager test groups pass, covering prior true/false, overlapping blockers, simulated respawn re-enabling, failed initial read, delayed release and teardown.
- Rojo build, Git whitespace checks and source matching pass. No new production script errors observed; existing Studio plugin/legacy asset warnings remain.

[Raw matrix](evidence/MODAL_BACKPACK_SPACE/matrix.results.json). Before/after phone captures: [before](evidence/MODAL_BACKPACK_SPACE/mobile-before.jpg), [after](evidence/MODAL_BACKPACK_SPACE/shop-phone-left.jpg). Additional screenshots: [phone right](evidence/MODAL_BACKPACK_SPACE/shop-phone-right.jpg), [desktop](evidence/MODAL_BACKPACK_SPACE/shop-desktop.jpg), [tablet](evidence/MODAL_BACKPACK_SPACE/shop-tablet.jpg), [narrow](evidence/MODAL_BACKPACK_SPACE/shop-narrow.jpg), [console](evidence/MODAL_BACKPACK_SPACE/shop-gamepad.jpg).

## Limits

Native purchase prompts/real receipts were not invoked. Existing checkout leaves the underlying Operations menu in the same blocking aggregate, so this code does not introduce a purchase-specific restoration path; confirmation transitions and cancellation were tested. Full native checkout/cancel remains follow-up commerce QA. Physical phone/tablet/gamepad hardware and real two-client Sync/Duo were not repeated. Screenshots and layout checks use Studio emulation; request/session previews use staged data through actual templates. No publication, real purchases or production player-data access occurred.
