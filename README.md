# <img src="branding/paper.svg" alt="" width="32" height="32"> Paper for Omarchy

[![Omarchy Marketplace](https://img.shields.io/badge/Omarchy-Marketplace-3465a4)](https://plugins.omarchy.org/plugin.html?id=telchar-works.paper)
[![GitLab CI pipeline](https://gitlab.com/telchar-works/paper/badges/main/pipeline.svg)](https://gitlab.com/telchar-works/paper/-/pipelines)

Paper adds a static, click-through matte to your displays. Follow Theme uses Shade highlights on light Omarchy themes and Lift shadows on dark themes. Either blend can be selected manually. This follows the desktop theme, including when an app or browser page uses a different palette of its own. Choose Fine grain, Smooth for an even matte, or Soft fiber for a coarser texture. The separate Desk Lamp adds a soft or amber glow from the top (default), left, right, or bottom. Light Bar sends a wide glow down from the top edge. Paper does not capture the screen or change display brightness settings.

**Left-click** the paper icon for the power switch, display status, and settings. **Right-click** to turn Paper on or off. Snooze pauses it for five minutes; use **Resume** to end the pause early. Paper saves your choices in `~/.config/omarchy/telchar-works.paper.json`.

Paper pauses on the display with a Hyprland fullscreen window on its active workspace, including fullscreen browser video and games that request fullscreen. It resumes automatically when you leave fullscreen. Maximized windows keep the matte. A borderless window that doesn't report fullscreen to Hyprland is treated as a normal window. Paper creates one overlay per display with shared settings. Fullscreen pause has been tested on one display; multiple physical displays are untested.

## Why this exists

I’m neurodivergent, and some screens just feel too loud. So I put a little weaponized autism to work and made Paper: a way to soften harsh highlights and give my desktop a more paper-like feel. I built it for myself, and I’m sharing it in case it makes someone else’s screen easier to spend time with.

I got the idea from what E-Ink readers like the Kindle do, after I noticed how calm they felt.

The research helped give me a starting point. The sources below cover display surfaces, glare, visual comfort, and blinking. None of them tested Paper. When I say Paper makes my screen feel calmer, I’m describing my own experience. I’m not claiming scientific evidence that Paper reduces eye strain or helps autistic or other neurodivergent people.

## Install

Paper has been tested on Omarchy 4.6.1 with the built-in Quickshell bar and Hyprland. The shader is bundled; you don't need any extra packages or a build step.

```sh
omarchy plugin add https://github.com/Telchar-Works/paper.git --enable
```

Click the Paper icon and switch it on. Paper starts with the effect off so enabling the widget doesn't change your display until you ask it to. To place it after the indicators in the default center cluster:

```sh
omarchy bar put telchar-works.paper --section centerBegin --after omarchy.indicators
```

From a terminal or a key binding:

```sh
omarchy-shell shell summon telchar-works.paper '{}'
omarchy-shell telchar-works.paper toggle
omarchy-shell telchar-works.paper snooze
omarchy-shell telchar-works.paper status
```

## Remove

`omarchy plugin disable telchar-works.paper` hides the widget and stops the effect without uninstalling it. To uninstall, run:

```sh
omarchy plugin remove telchar-works.paper
```

To discard your Paper preferences as well, delete `~/.config/omarchy/telchar-works.paper.json` after uninstalling.

## Implementation

Paper uses black and white alpha overlays to shade highlights or lift shadows, respectively. The shader generates the grain without sampling desktop pixels.

### Rebuild the shader (maintainers only)

After editing `paper.frag`, rebuild the checked-in shader with the latest stable Qt Shader Tools compatible with the supported Omarchy runtime. Qt Shader Tools 6.12.1 (Arch package `qt6-shadertools 6.12.1-1`) reproduces the current bundle byte for byte:

```sh
/usr/lib/qt6/bin/qsb --glsl '100 es,120,150' -o paper.frag.qsb paper.frag
```

[GitLab CI](https://gitlab.com/telchar-works/paper/-/pipelines) runs `verify-shader` against a pinned Arch Linux image and package archive snapshot. It rebuilds the bundle into a temporary file and fails if any byte differs from the committed bundle.

## Sources

- Lin, Y.-T., Lin, P.-H., Hwang, S.-L., Jeng, S.-C., & Liao, C.-C. (2009). Investigation of legibility and visual fatigue for simulated flexible electronic paper under various surface treatments and ambient illumination conditions. *Applied Ergonomics, 40*(5), 922–928. [doi:10.1016/j.apergo.2009.01.003](https://doi.org/10.1016/j.apergo.2009.01.003)
- Miyake-Kashima, M., Dogru, M., Nojima, T., Murase, M., Matsumoto, Y., & Tsubota, K. (2005). The effect of antireflection film use on blink rate and asthenopic symptoms during visual display terminal work. *Cornea, 24*(5), 567–570. [doi:10.1097/01.ico.0000151564.24989.38](https://doi.org/10.1097/01.ico.0000151564.24989.38)
- Agarwal, S., Goel, D., & Sharma, A. (2013). Evaluation of the factors which contribute to the ocular complaints in computer users. *Journal of Clinical and Diagnostic Research, 7*(2), 331–335. [doi:10.7860/JCDR/2013/5150.2760](https://doi.org/10.7860/JCDR/2013/5150.2760)
- Schenkman, B., Fukuda, T., & Persson, K. (1999). Glare from monitors measured with subjective scales and eye movements. *Displays, 20*(1), 11–21. [doi:10.1016/S0141-9382(98)00055-9](https://doi.org/10.1016/S0141-9382%2898%2900055-9)
- Sindt, C. W. (reviewed 2015). [Computer vision syndrome](https://uihc.org/health-topics/computer-vision-syndrome). *University of Iowa Health Care*.
- Muhamad, N., & Nor Amali, N. A. (2023). Digital display preference of electronic gadgets for visual comfort: A systematic review. *Iranian Journal of Public Health, 52*(8), 1565–1577. [doi:10.18502/ijph.v52i8.13396](https://doi.org/10.18502/ijph.v52i8.13396)
- Singh, S., Keller, P. R., Busija, L., McMillan, P., Makrai, E., Lawrenson, J. G., Hull, C. C., & Downie, L. E. (2023). Blue-light filtering spectacle lenses for visual performance, sleep, and macular health in adults. *Cochrane Database of Systematic Reviews*, (8), CD013244. [doi:10.1002/14651858.CD013244.pub2](https://doi.org/10.1002/14651858.CD013244.pub2)
- Faraj, C. (2020). The influence of computer screens on the blinking rate: A comparison with and without a screen. *JOJ Ophthalmology, 8*(3), 555736. [doi:10.19080/JOJO.2020.08.555736](https://doi.org/10.19080/JOJO.2020.08.555736)
- *Review of Optometry*. (2021, October 5). [Blinking dynamics contribute to DED](https://www.reviewofoptometry.com/news/article/blinking-dynamics-contribute-to-ded).
