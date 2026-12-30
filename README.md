# Basketball for Losers

*You are nobody. Or were.*

A small basketball career RPG built with Flutter. Create a player, train, play community league games and deal with the drama along the way.

## Gameplay

### Create your player

Pick a name, position (PG, SG, SF, PF or C), background, era and look. Era and appearance are cosmetic.

You have 45 stat points across nine stats, each from 1 to 20. All stats start at 5, which uses every point, so lower one stat to raise another. Selecting a background resets the stats and applies its trade-off:

| Background | +2 | -2 |
| --- | --- | --- |
| The Street Rat | Stealing | Discipline |
| Coach's Kid | Game Sense | Charisma |
| Prison Transfer | Defense | Free Throw |
| Washed-Up Has-Been | Inside Scoring | Shooting |

### Live your career

- **Training:** spend energy (5 maximum) to improve stats, build team loyalty or recover from injury. A rest day gives energy back.
- **Play Match:** play four quarters. Your stats, position, team loyalty and health affect your performance, and some moments ask you to make the call. Finishing a match moves you to the next week and refills your energy.
- **Story Events:** make choices, some of which roll a d20 plus one of your stats against a target. Which events appear depends on your background, the week and your last game result. Each happens once per career.
- **Stats:** see your skill radar chart, popularity, team loyalty and injury level.

### Saving

There is one save slot. The game saves when you open a screen from the home page, when a match ends and when you tap the save icon. Tap the save icon before quitting to keep your latest training or event results.

## Getting started

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.47 or later.

```sh
git clone https://github.com/ahmedo32/Basketball-For-Losers.git
cd Basketball-For-Losers
flutter pub get
flutter run
```

To run in a particular place, list the available devices with `flutter devices` and pass one with `-d`, for example `flutter run -d chrome`. The repository includes Android, iOS, web, Windows, macOS and Linux projects.

## Development

```sh
flutter test
flutter analyze
```

### Project layout

```text
lib/
  main.dart     App entry point and theme
  models/       Player and event data
  pages/        Game screens
  services/     Saving, story events and match moments
  widgets/      Radar chart and stat slider
assets/
  events.json         Story events
  match_moments.json  In-game decisions
test/
  game_test.dart
```

### Adding content

You can add story events and match moments by editing the JSON files in `assets/`.

**Story events** (`events.json`):

- `backgroundTriggers` lists background names, or `"all"`.
- `weekRange` is the first and last week the event can appear.
- `requiresLastResult` (optional) is `"win"`, `"loss"` or `"tie"`.
- Each choice has `text`, `successText` and `failText`. Add `statCheck` and `successThreshold` to make it a dice roll; without them it always succeeds.
- `statEffects`, `relationshipEffects` and `unlockStoryline` apply on success. `failEffects` applies on failure.

**Match moments** (`match_moments.json`):

- `quarters` lists when the moment can happen.
- `minDiff` and `maxDiff` (optional) limit it by score difference, yours minus theirs.
- `chance` (optional) is the probability, from 0 to 1, that the selected moment happens.
- `{margin}` in `prompt` is replaced with the score gap.
- Each choice has `text`, a `successChance` and `success` and `fail` outcomes. An outcome has `text` and optional `points`, `opponentPoints` and `loyalty`.

## License

[MIT](LICENSE) © 2026 Ahmet Akin

