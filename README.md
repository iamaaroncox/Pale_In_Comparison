# Pale In Comparison

I vibe-coded a small a macOS menu bar app that combines the mechanism of this blue light filter I have (it's just called Blue Light Filter) with the locking feature of Cold Turkey Blocker. Essentially it locks a filter over your screen for however long you want. Why? I noticed the blue light filter made my computer less stimulating and enticing when it was on, and it dampened the experience of watching tv and play video games. This app essentially makes your mac a lower-stim device. Try it out! It's tiny, the settings are fun, and the controls are simple.

## What it actually, mechanistically is

It doesn't change pixel values the way a color filter in systems settings does. It just superimposes a clear, click-through-able window over everything but the menu bar and mission control.
It's not strictly a blue-light filter. There are four setting for this clear window with a slider for each:
- Opacity: adjusts the opacity of the pane
- Warmth: adjusts its tone from grey to like a warm amber
- Grain: this is fun. It just adds static—random pixels. Makes it look a little grittier, idk. The random pixels are not affected by the warmth setting, you'll notice. I tried both ways and like this better.
- Vignette: even funner. It darkens the edges of the screen, kind of like when you're near death in a video game

The lock is super hardcore. The app runs as a LaunchAgent so you can't force quit it or even restart your computer to get out. Claude says:

"Someone determined can still get around it by turning Pale off in System Settings > General > Login Items, or by changing the system clock."

The longest lock time possible is 3 days

The filter can completely obscure the screen. I was having so much fun with that that I didn't cap the sliders at some reasonable values for opacity and grain and such. Instead, I capped the lock. As much as I'd like to let you completely disable your screen for 3 days (I'm tempted myself), I can't post this here if I do. You can't lock it if the Opacity and grain are too high. I tried hard and I really think this app can't break your computer.

## Design notes

The pane floats above even popup messages, so having an "are you sure? Confirm / cancel" pop up was not clean, because it was under the filter. So I put it in the menu bar drop down and it looks really nice. I tried giving more features to the lock, like alarm-clock-style scheduled locks and such, but the controls turned ugly and annoying, and that stuff isn't necessary. I kept it simple—no flowery UI stuff, just some toggles and sliders. 

## Build

Requires macOS 14.2 or later and Apple's command line tools (`xcode-select --install`). Xcode is optional.

```
sh build.sh
open "build/Pale In Comparison.app"
```

This makes a test version that always closes when you force quit it. For the real version, run `sh build.sh release`, copy the app from `build` to `/Applications`, and open it.
