# Easy Brew the Garmin watch app

## version change log

### 1.0.0 (not released yet)
#### Added features
* Advice after the shot: what to change next time, one thing at a time (first the dose, then the grind)
* Next shot from the results after a confirmation, the last three shots are kept (UP on the Ready and Results screens)
* Only the button controls the measurement, taps on the display do nothing
* Vibration exactly when the range begins and ends, can be turned off
* The screen lights up when the countdown ends
* BACK on the results goes to Ready, only from there out of the app
* Settings on the watch (DOWN, swipe up or menu on the Ready and Results screens)
  * dose and grind in tenths, yield; the yield follows a new dose in the same ratio
  * basket: Double 18 g or Single 8 g, the size can be changed
  * own time ranges, the total is their sum, with reset to default
  * rows closer to each other than in the system menu
  * delay start: countdown before the measurement, switch the machine on at 0
* New default range for extraction 20-25 s, total 25-35 s
* New icon in better resolution
* Redesign
  * first phase is called First drops everywhere
  * removed Done state and goes now directly to results
  * results show the ranges, so they are clear also on black and white displays
#### Fixed bugs
* builds with the strict type check (`monkeyc -l 3`)

### 0.9.5 (2023-09-15)
#### Added feature
* vibration when entering and leaving the interval

### 0.9.1 (2023-07-23)
* Bug fixes
  * brew time lower value color

## Planned 
### features
* vibrate (DONE) or beep when entering or leaving interval
* create propper icon for app (half way there)
* more supported languages and localization
### bugs
* icon is not working