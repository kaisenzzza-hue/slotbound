# Bellwood Watch · Reading the interface

[Player guide](README.md) · [Phase 11 checks](tests/acceptance.md) · [Run summaries and wave logs](verification/phase11/results.txt)

The game draws at 640 × 360. The default 1280 × 720 window shows each game pixel at twice its width and height. Use that size for larger text. All three modes share the controls, selection markers and battle reports.

## Choosing a watch

![Fenn watches the village across the lake](verification/moonrise/moonrise.png)

**New Game** is first on a fresh profile. A readable checkpoint puts [Continue](verification/moonrise/moonrise_return.png) first. Choose a [mode and difficulty](verification/endless/campaigns.png) or view the [save cards](verification/endless/continue.png). Classic and Long Watch show the party, marks and campaign progress. [Endless](ENDLESS.md) shows your best clear count for the selected difficulty. Each mode has its own checkpoint.

The jade ribbon marks your selection. Point and click, or move with **Tab**, **Shift+Tab** or the arrows and select with **Enter** or **Space**. **J** opens the Field Guide. **Esc** returns from a panel. **Quit** is the last row. On the field, a teal tab with a diamond identifies the open view.

The [12-second loop](verification/moonrise/Moonrise.gif) pauses while panels are open. Choose **Settings → Animation → Reduced** to freeze it. See [editing the title art in LibreSprite](art/title/source/README.md) for dimensions, layer order and export instructions.

## Preparing the field

![Classic preparation with the reel cabinet at left, wave ribbon above the field, navigation on the right and item shortcuts below](verification/phase11/ui_field.png)

| Indicator | How to read it |
| --- | --- |
| Hanging badge | Classic shows remaining hearts beside the reel cabinet. Long Watch shows the current wave under a bell. |
| Pack or lessons | Classic spends supplies on pulls. [Long Watch](verification/phase11/long_arrival21.png) spends lessons on [training](verification/phase11/long_train.png). The coin counts marks in either mode. |
| Shield | In preparation this is deployed allies over command capacity. A [guest count](verification/phase13/guests_cores.png) at the top shows how many are above command. In battle the shield shows allies standing over the number who started the fight. |
| Crown and ribbon | **Boss +3** means a boss in three waves. **Boss** means this wave. The large middle number is the current wave. Select the ribbon or press **F** to scout. |
| Right tabs | Use **Scout** while planning and **Recap** in battle. **Rank** opens Classic's forms. **Train** opens Long Watch training. **Field** closes the shop or a unit card. |

Mint corners identify [new companions](verification/phase13/twins.png) from Fate or the Long Watch story. Gold corners show your selection. When the field is full, the footer tells you how many allies will fight. Hovering a control temporarily replaces this with a contextual hint.

A [matched pull](verification/phase11/match.png) lights the winning lines and counts new allies. The reserve shows who can be placed next. Drag the portrait onto open ground. The field prompts distinguish a valid placement, a move and a blocked spot.

Select an ally to inspect its [stats, skill, three equipment slots, traits and imprints](verification/phase11/ui_unit.png). During a drag or keyboard move, **Keep U02** means U02 will receive the combination. Check the named recipient and available actions before releasing. The [numbered cards](verification/phase11/promote.png) compare an absorption with the available promotion paths. Back out to keep both allies.

### Experience and protection

![A level 9 Ward comparing its two rank 2 branches](verification/phase14/growth.png)

Select a unit during preparation. Its [level bar](verification/phase14/awakened.png) appears below the core controls. **I** opens Growth and returns to the field. **K** toggles protection from donation and retirement. You can still move a protected ally, give it equipment and promote it as the receiver. When comparing branches, read the [base stats](verification/phase14/comparison.png) at the bottom left before confirming a trait.

Each filled segment represents a victory with that unit. Nine segments mean level 10. A level 10 ally with three stars gains a halo. During combat, the party list briefly names the [awakening that triggered](verification/phase14/gift_2.png). The [report](verification/phase14/xp_report.png) counts level gains, and **Details** shows each unit's [before and after levels](verification/phase14/xp_details.png). [Unit growth](ROSTER.md#experience-and-awakening) explains the bonuses and class abilities.

## Choosing gear

- The five shortcuts below the field show pouch items first. A lower-right number is the mark price. An upper-left number is an owned item's level. [Hover or focus](verification/phase11/ui_hint.png) to check the name, rarity and price or owner.
- In the [shop](verification/phase11/ui_shop.png), count the diamonds under each icon. One means Common, two Uncommon, three Rare and four Legendary. The selected card has bright corners. Coral prices and **Need** show when marks are short.
- Check the owner in the detail panel before moving gear. **U01** is unit 1. **Pouch** means unequipped. Compare [current and next effects](verification/phase11/before_level.png) before choosing **Upgrade**. The [new level and remaining cost](verification/phase11/upgraded.png) appear immediately. **Max Level** means there is no further upgrade, even for gear still on sale.

## Following combat

The [two-core layout](verification/phase11/ui_sockets.png) keeps both socket summaries clear of the heart counter. In the [party list](verification/phase11/guide_party.png), **W**, **M** and **E** are starting bell groups. Hover or focus an ally row to locate that fighter and read health, damage and healing. A coral bar warns at one quarter health or below. **Out** indicates a fallen ally. The gold strip tracks a timed skill.

Watch the [boss bar and phase warning](verification/phase11/ui_boss.png) between the core indicators. Press **P** to [pause](verification/phase11/ui_pause.png). **View Paused Field** hides the menu and keeps combat frozen. **Resume** restarts it. The [wave report](verification/phase11/victory.png) shows foes down, survivors and time. Use **Details** for individual statistics. Long Watch shows the [next region](verification/phase11/long_win10.png) at each crossing.

## Visual comparison

Compare the [old title](verification/phase11/before_title.png) with the [new title](verification/phase11/ui_title.png) and the [old two-core field](verification/phase11/before_sockets.png) with the [updated field](verification/phase11/ui_sockets.png). Screenshots are native Godot frames from isolated runs. Parties and stock can vary between captures. The comparison images in this section show Phase 11. The level and awakening displays arrived in Phase 14.
