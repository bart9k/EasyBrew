# Easy Brew

An espresso timer for Garmin watches. It times the first drops and the extraction, and after the shot it tells you what to change for the next one.

![Easy Brew: dial in your espresso](docs/hero.png)

Everything stays on the watch. Once installed, the app needs no phone, account or internet connection.

## Get started
1. **Install Easy Brew** from the [Connect IQ Store](https://apps.garmin.com/en-US/apps/5967f5aa-4c1c-47af-9a30-064bc48a34e0).
2. **Press START.** A short countdown begins, turn on the machine at 0.
3. **Press START again** when the first drops appear, and once more when you stop the machine.

Then you get one piece of advice, for example "Too fast. Grind finer." It is always one change at a time, first the dose, then the grind.

## On the watch
- START starts the shot, moves to the next phase and offers a new shot. A tap on the screen does nothing, so you cannot stop the timer by accident.
- UP or a swipe down shows your last three shots.
- DOWN or a swipe up opens the settings: dose, yield, grinder setting, basket, time ranges, delay start and vibration.
- BACK cancels the countdown, or goes from the results to Ready.
- The watch vibrates when a time range begins and ends, twice at the end of the extraction.
- On watches that support app glances, your current dose and yield are in the glance list.

The default ranges are 5-10 s for the first drops, 20-25 s for the extraction and 25-35 s in total.

The app speaks English.

## What is in here
- `source/`: the Connect IQ app in Monkey C, tests are in `source/test/`
- `resources/`: texts and icons
- `docs/`: the picture above

What changed in each version is in the [changelog](CHANGELOG.md).

## Development
You need Java, the Connect IQ SDK with the devices from `manifest.xml`, and your own [developer key](https://developer.garmin.com/connect-iq/connect-iq-basics/getting-started/). Build the app for one watch, here the Forerunner 955:

    monkeyc -f monkey.jungle -d fr955 -l 3 -o bin/EasyBrew.prg -y ~/developer_key.der

Tests run in the simulator, start it first with `connectiq`:

    monkeyc -f monkey.jungle -d fr955 -l 3 -t -o bin/EasyBrew-test.prg -y ~/developer_key.der
    monkeydo bin/EasyBrew-test.prg fr955 -t

## Help
Questions and problems: open an issue here, or use the contact form on [bart9k.net](https://bart9k.net/contact/?topic=easybrew).

Easy Brew is an independent project, not made or endorsed by Garmin.
