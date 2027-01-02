## 0.6.0

* Drop support to EOL rubies.
* Support kwargs for ruby 3.0+.

## [0.307.2](https://github.com/state-machines/state_machines/compare/state_machines/v0.307.1...state_machines/v0.307.2) (2027-01-02)


### Bug Fixes

* pass keyword arguments to class methods called in a state's block ([#205](https://github.com/state-machines/state_machines/issues/205)) ([a768757](https://github.com/state-machines/state_machines/commit/a7687572329b4b9357128fdf9501f461354dc7b3))

## [0.307.1](https://github.com/state-machines/state_machines/compare/state_machines/v0.307.0...state_machines/v0.307.1) (2027-01-01)


### Bug Fixes

* accept an array of events in the :on requirement of valid_for/transitions_for ([#203](https://github.com/state-machines/state_machines/issues/203)) ([fb52a77](https://github.com/state-machines/state_machines/commit/fb52a77a2c1a7141f975ac9c43e62830a8df0fc9))
* keep collection order when filtering events by an array of :on names ([68f231a](https://github.com/state-machines/state_machines/commit/68f231a36b7dae9eae0c4d5f5a84cdef9b2fc49d))

## [0.307.0](https://github.com/state-machines/state_machines/compare/state_machines/v0.306.1...state_machines/v0.307.0) (2026-12-31)


### Upgrade Notes

* Keywords given to `new` reach the parent's `initialize` as keywords. A parent that takes both a hash and keywords, e.g. `initialize(attributes = {}, **options)`, used to get them as the hash; pass `new({ name: 'x' })` for that ([#197](https://github.com/state-machines/state_machines/issues/197)).
* The test helpers now check the machine they are given. Tests that passed by checking an event of another machine will fail ([#200](https://github.com/state-machines/state_machines/issues/200)).
* `assert_sm_event_triggers` and `refute_sm_event_triggers` raise `ArgumentError` for an unknown machine name instead of defining the machine ([#201](https://github.com/state-machines/state_machines/issues/201)).


### Features

* let can_&lt;event&gt;? and friends ask guards with event arguments ([#198](https://github.com/state-machines/state_machines/issues/198)) ([b590cb4](https://github.com/state-machines/state_machines/commit/b590cb42dfae380b8c434f9f6742fc32dc69dd08))


### Bug Fixes

* check the event of the given machine in the test helpers ([#200](https://github.com/state-machines/state_machines/issues/200)) ([2b2d404](https://github.com/state-machines/state_machines/commit/2b2d404d4cf9239c4795c6a734890a78390a5845))
* look up the machines behind a delegator in the test helpers ([#201](https://github.com/state-machines/state_machines/issues/201)) ([a078232](https://github.com/state-machines/state_machines/commit/a07823206e7e40de3eec14f0c2c0ceed84c9a046))
* pass keyword arguments to the parent's initializer ([#197](https://github.com/state-machines/state_machines/issues/197)) ([da7e57c](https://github.com/state-machines/state_machines/commit/da7e57c91fe496350d687c14974d4b788aa62589))

## [0.306.1](https://github.com/state-machines/state_machines/compare/state_machines/v0.306.0...state_machines/v0.306.1) (2026-12-25)


### Bug Fixes

* read the stored value for every transition of an event collection ([#195](https://github.com/state-machines/state_machines/issues/195)) ([abb454a](https://github.com/state-machines/state_machines/commit/abb454a93232be05c5fe3619fdb8d4eb22ab4602))

## [0.306.0](https://github.com/state-machines/state_machines/compare/state_machines/v0.305.0...state_machines/v0.306.0) (2026-12-04)


### Features

* let integrations claim predicate conflicts ([#193](https://github.com/state-machines/state_machines/issues/193)) ([ac52bb2](https://github.com/state-machines/state_machines/commit/ac52bb280da211c2be0d151d1d7d636e87caff4d))

## [0.305.0](https://github.com/state-machines/state_machines/compare/state_machines/v0.304.0...state_machines/v0.305.0) (2026-11-17)


### Features

* add Transition#persisted? ([f696130](https://github.com/state-machines/state_machines/commit/f6961304e97f4d7b55c8305da5598bd011b0b1ca))

## [0.304.0](https://github.com/state-machines/state_machines/compare/state_machines/v0.303.0...state_machines/v0.304.0) (2026-11-17)


### ⚠ BREAKING CHANGES

* an around_transition no longer spans valid? and the following save; it wraps the save. Transition#paused?, #resumable? and #resume!, StateMachines::PausableFiber and the fiber: option of transition collections are removed; Transition#previewed? reports a preview in progress.
* before, after, around and do are reserved keys in a transition's hash. A state named :after used as a hash key must be written `transition from: :after, to: :parked`; the ArgumentError says so.

### Features

* add before:/after:/around: callbacks to transition branches ([97749ff](https://github.com/state-machines/state_machines/commit/97749ff673bec52e4ce0fea6f95e076e23810e2f))


### Bug Fixes

* end a preview with the full run and fail it with later machines ([1d93594](https://github.com/state-machines/state_machines/commit/1d93594c1eba2ff64dc15200e4efc8435ec43393))
* keep preview bookkeeping only from a successful preview to its full run ([1c0e1e1](https://github.com/state-machines/state_machines/commit/1c0e1e16105d3fbd4845dda0ec3b61de5d938ac6))
* list only valid keys for a state context transition ([3dfb8e3](https://github.com/state-machines/state_machines/commit/3dfb8e3ac6deca14fff759a438a784266f8d4539))
* preview every before callback and evaluate each condition once ([c384066](https://github.com/state-machines/state_machines/commit/c384066dfdc30a525efac404ca82672a1c8055ab))
* preview transitions instead of pausing them across calls ([7aad05a](https://github.com/state-machines/state_machines/commit/7aad05a5b3e0b7eca1fb678c61659bacf5c91c32))
* read transition callback keys the same way everywhere ([1fc0e94](https://github.com/state-machines/state_machines/commit/1fc0e941d0a344aab6e7d637ad0fabf22e45702f))
* resume a paused transition with the context it paused in ([6c9670c](https://github.com/state-machines/state_machines/commit/6c9670cce9c033800db823ebcdf1839cf8b5a793))
* run a paused transition's action when resuming without fibers ([e361f04](https://github.com/state-machines/state_machines/commit/e361f047499bd8cea9dea6efe0475b696528ccfb))
* run failure callbacks when a preview halts or fails ([7c47fd1](https://github.com/state-machines/state_machines/commit/7c47fd13a0425834c984d800277354b67266100c))

## [0.303.0](https://github.com/state-machines/state_machines/compare/state_machines/v0.302.0...state_machines/v0.303.0) (2026-11-17)


### Features

* add Callback#callables ([870c68d](https://github.com/state-machines/state_machines/commit/870c68d9e586b734d7ab2409e48bdb2e738bdd78))
* add StateMachines::EvalHelpers.validate_eval_string ([8e492eb](https://github.com/state-machines/state_machines/commit/8e492ebe3036cc2c58dc274d7cede35a643ec918))


### Bug Fixes

* ask each state matcher once in StateCollection#match ([229fb33](https://github.com/state-machines/state_machines/commit/229fb33c099fd9b83ab3e2a5ce17acc6dcb3aee1))
* decide state context fallbacks up front instead of rescuing ([dfe7a7e](https://github.com/state-machines/state_machines/commit/dfe7a7eb5a4b03d3234935b60d39380a5e0e0041))
* find states by value the way State#matches? does ([762ac1e](https://github.com/state-machines/state_machines/commit/762ac1e008bcc11f73590dc4aa28033502d25785))
* forward keyword arguments through state context methods ([87dbada](https://github.com/state-machines/state_machines/commit/87dbadafa7fee879ad28862a5c61c51e90a3cd37))
* handle user names in generated methods without eval ([e793684](https://github.com/state-machines/state_machines/commit/e79368481863a8f66708ba2a92594a3bf9d776b6))
* keep a protected action protected when hooked ([c01a375](https://github.com/state-machines/state_machines/commit/c01a37570436a94cb2e436812fde6936e2d0d5e8))
* keep the nil state distinct from a state named :"" ([e8e8640](https://github.com/state-machines/state_machines/commit/e8e8640d34216994f6c18f4c3a1864d1e47474b0))
* keep the user's block in a callback bound to the object ([d029c65](https://github.com/state-machines/state_machines/commit/d029c65c12122e166d849ea8a243f2762c5ce93f))
* make assert_sm_possible_transitions work ([5b51103](https://github.com/state-machines/state_machines/commit/5b511038199d6b7b38b1ebfa74cc130e04e78412))
* make StateMachines::InvalidContext a NoMethodError ([e936bca](https://github.com/state-machines/state_machines/commit/e936bca60c1462c74e2c8ec9b29f9658b9c8677a))
* match transition callbacks in assert_before/after_transition ([3de380d](https://github.com/state-machines/state_machines/commit/3de380df15706b2008f950a5423bb5d413f67b91))
* resolve state and event names in the test helper assertions ([06b2c91](https://github.com/state-machines/state_machines/commit/06b2c91269d9e34d805a9ca2ecc5f2c391ac2dd0))
* run every core test file ([225a11c](https://github.com/state-machines/state_machines/commit/225a11c429a7ba41123212b927f15180e684d556))
* scope private state context methods to their state ([9baa75e](https://github.com/state-machines/state_machines/commit/9baa75e4c4288b3da842c6c27736b9f5ed7234e4))

## [0.302.0](https://github.com/state-machines/state_machines/compare/state_machines/v0.301.2...state_machines/v0.302.0) (2026-11-16)


### ⚠ BREAKING CHANGES

* move async mode to state_machines-async

### Features

* move async mode to state_machines-async ([a3c4640](https://github.com/state-machines/state_machines/commit/a3c4640a6c1e89c9995dad94fa0c76ab00d2c0f6))


### Bug Fixes

* let extensions take creation options, integration defaults included ([583ad63](https://github.com/state-machines/state_machines/commit/583ad63d58c023556ea2f76579109fd86fc1e653))

## [0.301.2](https://github.com/state-machines/state_machines/compare/state_machines/v0.301.1...state_machines/v0.301.2) (2026-11-16)


### Bug Fixes

* assert_sm_immediate_execution checks what the event did, not how long it took ([162150d](https://github.com/state-machines/state_machines/commit/162150d9ca6e8184a9ab590824619fca16b8bf2a))

## [0.301.1](https://github.com/state-machines/state_machines/compare/state_machines/v0.301.0...state_machines/v0.301.1) (2026-11-15)


### Bug Fixes

* assert_sm_async_event_methods uses its message argument ([05dfd2c](https://github.com/state-machines/state_machines/commit/05dfd2c5cc6925e57fff6a99daf8171c08b345aa))

## [0.301.0](https://github.com/state-machines/state_machines/compare/state_machines/v0.300.0...state_machines/v0.301.0) (2026-11-15)


### ⚠ BREAKING CHANGES

* copies get their own lock; reopened machines apply or refuse options ([#181](https://github.com/state-machines/state_machines/issues/181))

### Features

* keep integration options on the machine ([b96cf57](https://github.com/state-machines/state_machines/commit/b96cf575d69473eaba5be6f9beb6272003f00b7c))


### Bug Fixes

* copies get their own lock; reopened machines apply or refuse options ([#181](https://github.com/state-machines/state_machines/issues/181)) ([27d5d5c](https://github.com/state-machines/state_machines/commit/27d5d5c7559d609c6abc7f7cbfc6c471630f2fa8))


### Miscellaneous Chores

* release 0.301.0 ([1801d11](https://github.com/state-machines/state_machines/commit/1801d110a1e3d8730f8d1e4c0e4a4f18990ee4e8))

## [0.300.0](https://github.com/state-machines/state_machines/compare/state_machines/v0.202.0...state_machines/v0.300.0) (2026-11-15)


### ⚠ BREAKING CHANGES

* comparisons against true (`vehicle.ignite == true`, `assert_equal true, vehicle.ignite`, `results.count(true)`) no longer match a success; test for truthiness or StateMachines::Transition. fire_events still returns true on success.

### Features

* drop support for Ruby &lt; 3.4 ([838199a](https://github.com/state-machines/state_machines/commit/838199a860e17135bcdf8cb26ac00f893ec6c1a0))
* expose state guard conditions on Branch ([9da1a0c](https://github.com/state-machines/state_machines/commit/9da1a0cc83bc971d9b7629192c278f88138130d4))
* expose why an event was refused ([855fb83](https://github.com/state-machines/state_machines/commit/855fb8371cab3aeba20314bc39c7f11506f8a1f5))
* return the performed transition from a successful event ([42e7410](https://github.com/state-machines/state_machines/commit/42e74100ebf8bdcaa95f7ee789692b1326a3362d))
* run tests with padded_cell on CRuby ([#179](https://github.com/state-machines/state_machines/issues/179)) ([6d9e778](https://github.com/state-machines/state_machines/commit/6d9e7784cffea9679ca6a77742fb7c6a24f8bb55))
* **test_helper:** assert refusal reasons ([5165f5e](https://github.com/state-machines/state_machines/commit/5165f5e3b51a7ea2d659cbc5abeec5b5153afb6f))


### Bug Fixes

* a one-way async transition succeeds once ([6289132](https://github.com/state-machines/state_machines/commit/6289132b8f72e0037d1ed53dafb91c3c99fb0072))
* admit every transition through one claim ([dcf9617](https://github.com/state-machines/state_machines/commit/dcf9617a2f7df494852149ca2e1954b2058efff2))
* claim an attribute before reading its source state ([bdad5ec](https://github.com/state-machines/state_machines/commit/bdad5ec3fe9319beb245f1435870246db1947582))
* make Event, State and Branch #draw work with STDIORenderer ([ea2f5cc](https://github.com/state-machines/state_machines/commit/ea2f5ccde08bc6669853da07359e8bf3a69afd5b))
* read guarded machine state through its attribute ([f0d5abf](https://github.com/state-machines/state_machines/commit/f0d5abf292aa506f7d53207b7da93a53a0eb9682))
* reject empty state guards ([e5688b6](https://github.com/state-machines/state_machines/commit/e5688b6c73f19143cd7b67ad6cd70a0ff4f810be))
* run an async collection's callbacks and action once ([8865d8e](https://github.com/state-machines/state_machines/commit/8865d8e3d195da46574d075e216e5cb24dd202f0))
* show state guards in STDIORenderer output ([10dc8ae](https://github.com/state-machines/state_machines/commit/10dc8ae4fb2280934cd05f45b1b32705d4e06a2e))
* **test_helper:** describe the transition returned by a successful event ([f003c4f](https://github.com/state-machines/state_machines/commit/f003c4f174146050edf9e311f9472e4df663ab42))

## [0.202.0](https://github.com/state-machines/state_machines/compare/state_machines/v0.201.0...state_machines/v0.202.0) (2026-07-18)


### Features

* show owner class and source location in method conflict warnings ([#171](https://github.com/state-machines/state_machines/issues/171)) ([d6183d1](https://github.com/state-machines/state_machines/commit/d6183d1cd780ae5c4c9e9bc594be660e2604fd13))

## [0.201.0](https://github.com/state-machines/state_machines/compare/state_machines/v0.200.0...state_machines/v0.201.0) (2026-06-12)


### Bug Fixes

* complete nested attribute event transitions in the same action cycle ([6295cc0](https://github.com/state-machines/state_machines/commit/6295cc0f87ba8feda1e18f54947e22ba3b7860bc))

## [0.200.0](https://github.com/state-machines/state_machines/compare/state_machines/v0.101.0...state_machines/v0.200.0) (2026-06-11)


### Features

* consolidate duplicated internal logic ([c1507a0](https://github.com/state-machines/state_machines/commit/c1507a07fc37a84b5bd308be086a5c01e608f394))
* consolidate duplicated internal logic ([20c2408](https://github.com/state-machines/state_machines/commit/20c24088092b146a977f66552b3d62f85dcf656f))

## [0.101.0](https://github.com/state-machines/state_machines/compare/state_machines/v0.100.4...state_machines/v0.101.0) (2026-03-22)


### Features

* add hook to defer conflicting attribute default check ([4c0aea0](https://github.com/state-machines/state_machines/commit/4c0aea0228eba97dea55891f900189447a7b9a3c))
* add hook to defer conflicting attribute default check ([dfc244a](https://github.com/state-machines/state_machines/commit/dfc244a227196c20bb9cfcfa6275bf326b5093d6))


### Bug Fixes

* force release ([21c5a7f](https://github.com/state-machines/state_machines/commit/21c5a7f8f88d163d1469625678b6a8d7529b026e))
* remove bump-patch-for-minor-pre-major so feat bumps minor version ([0c384e5](https://github.com/state-machines/state_machines/commit/0c384e5fac59f221a6abb48759da94dbf6ebaebe))

## [0.100.4](https://github.com/state-machines/state_machines/compare/state_machines/v0.100.3...state_machines/v0.100.4) (2025-10-10)


### Bug Fixes

* export and restore Thread.current storage from Fiber to after callbacks ([#152](https://github.com/state-machines/state_machines/issues/152)) ([38ba8ca](https://github.com/state-machines/state_machines/commit/38ba8ca56497d0af15798ac972cff6e64856630d))

## [0.100.3](https://github.com/state-machines/state_machines/compare/state_machines/v0.100.2...state_machines/v0.100.3) (2025-09-27)


### Bug Fixes

* preserve Thread.current storage object identity across Fiber boundaries ([#152](https://github.com/state-machines/state_machines/issues/152)) ([#156](https://github.com/state-machines/state_machines/issues/156)) ([ff79cd4](https://github.com/state-machines/state_machines/commit/ff79cd4742b9cb9b48ac9091eeb89a5aabf75a6f)), closes [#157](https://github.com/state-machines/state_machines/issues/157)

## [0.100.2](https://github.com/state-machines/state_machines/compare/state_machines/v0.100.1...state_machines/v0.100.2) (2025-09-11)


### Features

* Fix Thread.current/Fiber deadlock in pausable transitions ([#152](https://github.com/state-machines/state_machines/issues/152)) ([#153](https://github.com/state-machines/state_machines/issues/153)) ([7472b51](https://github.com/state-machines/state_machines/commit/7472b51c2d8d0dd7fe2e0f8044cc55d9119d536d))

## [0.100.1](https://github.com/state-machines/state_machines/compare/state_machines/v0.100.0...state_machines/v0.100.1) (2025-07-25)


### Features

* allow integration to append their own options ([#150](https://github.com/state-machines/state_machines/issues/150)) ([0540d3b](https://github.com/state-machines/state_machines/commit/0540d3be07ab28c6d73353b2f2c99936b8abb8b3))

## [0.100.0](https://github.com/state-machines/state_machines/compare/state_machines/v0.50.0...state_machines/v0.100.0) (2025-07-16)


### Features

* replace deprecated callc with Fiber ([#147](https://github.com/state-machines/state_machines/issues/147)) ([2ca2b29](https://github.com/state-machines/state_machines/commit/2ca2b29caa13500d29b65957cecfe0578e5800ce))

## [0.50.0](https://github.com/state-machines/state_machines/compare/state_machines/v0.40.0...state_machines/v0.50.0) (2025-07-12)


### Features

* Add coordinated state management guards ([#145](https://github.com/state-machines/state_machines/issues/145)) ([97eb6ef](https://github.com/state-machines/state_machines/commit/97eb6ef28958e7a6a61fed205e5e02752a95b6a4))

## [0.40.0](https://github.com/state-machines/state_machines/compare/state_machines/v0.31.0...state_machines/v0.40.0) (2025-07-12)


### Features

* add async support with declarative async: true parameter ([#144](https://github.com/state-machines/state_machines/issues/144)) ([5fcbbd7](https://github.com/state-machines/state_machines/commit/5fcbbd72cd7c43c6e946afd242e85b0d9c781251))


### Bug Fixes

* prevent event_transition overwriting with multiple state machines ([fab957e](https://github.com/state-machines/state_machines/commit/fab957e6c4deb5486f5f817f98e410d17d2a45bf))
* prevent event_transition overwriting with multiple state machines ([a8c6017](https://github.com/state-machines/state_machines/commit/a8c60175bd0f7b8c0ea65c5f50229be94bc314c5))

## [0.31.0](https://github.com/state-machines/state_machines/compare/state_machines/v0.30.0...state_machines/v0.31.0) (2025-06-29)


### Features

* modernize codebase with Ruby 3.2+ features ([#134](https://github.com/state-machines/state_machines/issues/134)) ([b3ab92d](https://github.com/state-machines/state_machines/commit/b3ab92de9c90826a521097a863a137fd2cb429c2))
* respect ignore_method_conflicts in State#add_predicate ([#139](https://github.com/state-machines/state_machines/issues/139)) ([d897c50](https://github.com/state-machines/state_machines/commit/d897c5042aa4b6160da80b73fc352da0f2aacd8e)), closes [#135](https://github.com/state-machines/state_machines/issues/135)


### Bug Fixes

* Add run_action as a hash option ([#137](https://github.com/state-machines/state_machines/issues/137)) ([d213cd0](https://github.com/state-machines/state_machines/commit/d213cd0fa1e5ba51dce81816672ed0532ee364b0))
* Passing event arguments to guards ([#132](https://github.com/state-machines/state_machines/issues/132)) ([4e21b79](https://github.com/state-machines/state_machines/commit/4e21b79a16d2ea3ef6fcb3e882fb2b6288f0c132))


### Miscellaneous Chores

* release 0.31.0 ([c75d9b8](https://github.com/state-machines/state_machines/commit/c75d9b84cf0b2cc6a2a7ec2f9262fd5bb2db5adf))

## [0.30.0](https://github.com/state-machines/state_machines/compare/state_machines/v0.20.0...state_machines/v0.30.0) (2025-06-19)


### Features

* add basic safety check for eval_helpers ([#126](https://github.com/state-machines/state_machines/issues/126)) ([604e3e6](https://github.com/state-machines/state_machines/commit/604e3e6f3958f2b4be7a9fcbac9502b4583946de))
* add more test_helper after receiving feedback ([#128](https://github.com/state-machines/state_machines/issues/128)) ([4f3ab0a](https://github.com/state-machines/state_machines/commit/4f3ab0a4733d2aabfe78b193cde426b354e96d33))
* add support to kwargs ([#130](https://github.com/state-machines/state_machines/issues/130)) ([9be0c8f](https://github.com/state-machines/state_machines/commit/9be0c8f6cd20990745878bfd0dd4ce6d6c8ff8a1))


### Bug Fixes

* extract internal into modules ([#131](https://github.com/state-machines/state_machines/issues/131)) ([9f4850d](https://github.com/state-machines/state_machines/commit/9f4850d032d374239cf261cc4abcfed09e49ea3d))
* restore jruby support and tests ([#129](https://github.com/state-machines/state_machines/issues/129)) ([2bcb42e](https://github.com/state-machines/state_machines/commit/2bcb42e80afff2eefb29c475cd667184061109ab))

## [0.20.0](https://github.com/state-machines/state_machines/compare/state_machines/v0.10.1...state_machines/v0.20.0) (2025-06-17)


### Features

* remove Hash hack that haunted me for years ([#122](https://github.com/state-machines/state_machines/issues/122)) ([8e5de38](https://github.com/state-machines/state_machines/commit/8e5de3867aed2599d4ada6f32ced2bf95c328f9f))

## [0.10.1](https://github.com/state-machines/state_machines/compare/state_machines/v0.10.0...state_machines/v0.10.1) (2025-06-15)


### Features

* expose test helper ([74d2f5b](https://github.com/state-machines/state_machines/commit/74d2f5bb9b4718c1acfc9d11fc4bdf9a2d713622))
* expose test helper ([170f277](https://github.com/state-machines/state_machines/commit/170f27708ab324c0622db462e76db79a181dafd4))

## [0.10.0](https://github.com/state-machines/state_machines/compare/state_machines-v0.6.0...state_machines/v0.10.0) (2025-05-28)


### Features

* Add `all.except` as an alias for `all -` ([da99aee](https://github.com/state-machines/state_machines/commit/da99aeefa4ec99dc72da188d09a14227e49e8412))
* Allow customization of default error messages ([106033f](https://github.com/state-machines/state_machines/commit/106033fea5120a98790d73a6d155c60bcd39ffb6))
* drop support ruby prior 2.7. ([#87](https://github.com/state-machines/state_machines/issues/87)) ([f9cb1e0](https://github.com/state-machines/state_machines/commit/f9cb1e0aa80a7465e1677a80265fa5ae270cb1f9))
* Drop support to ruby prior 3.0 ([#95](https://github.com/state-machines/state_machines/issues/95)) ([0ce8030](https://github.com/state-machines/state_machines/commit/0ce80309941fccd208dfbe9a88b7590d9cae8717))
* improve STDIO renderer ([4ee3edc](https://github.com/state-machines/state_machines/commit/4ee3edc58e67d313f07fc9e125373db0e12a84b2))
* introduce STDIO renderer ([#109](https://github.com/state-machines/state_machines/issues/109)) ([1bee973](https://github.com/state-machines/state_machines/commit/1bee973af26cbe969fd3e9ae094c6829e995b251))


### Bug Fixes

* enhance evaluate_method to support keyword arguments and improve block handling for Procs and Methods ([8b6ebb1](https://github.com/state-machines/state_machines/commit/8b6ebb1ece7cb4a2b7e51f6c752af9ae437b30c0))
* extract Machine class_methods to it own file to reduce file loc ([5d56ad0](https://github.com/state-machines/state_machines/commit/5d56ad036cc4a9d99650764891dca72bdc697b39))
* Implement conflict check in State#add_predicate ([316cb1a](https://github.com/state-machines/state_machines/commit/316cb1a663169127dac8e24508fed785505f483a))
* improve method argument handling to support jruby and truffleruby and add temporary evaluation for strings ([64f9cca](https://github.com/state-machines/state_machines/commit/64f9cca3d1b744e49e9caadfc21d5ff2aa930c5c))
* update documentation and improve STDIO renderer ([15bcd40](https://github.com/state-machines/state_machines/commit/15bcd403e5f0a24fde8d9b8be6b642ab0fcf851f))
* use symbol syntax for instance variable checks ([75a832c](https://github.com/state-machines/state_machines/commit/75a832c39cf2d8a6c29be5b13d7e454cd179c834))
* use symbol syntax for instance variable checks ([0f01465](https://github.com/state-machines/state_machines/commit/0f014651b4709e707d658517e3f85e366f45bac5))

## 0.5.0

*   Fix states being evaluated with wrong `owner_class` context

*   Fixed state machine false duplication

*   Fixed inconsistent use of :use_transactions

*   Namespaced integrations are not registered by default anymore

*   Pass `static: false` in case you don't want initial states to be forced. e.g.

    ```ruby
    # will set the initial machine state
    @machines.initialize_states(@object)

    # optionally you can pass the attributes to have that as the initial state
    @machines.initialize_states(@object, {}, { state: 'finished' })

    # or pass set `static` to false if you want to keep the `object.state` current value
    @machines.initialize_states(@object, { static: false })
    ```
