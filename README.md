<p align="center"><img src="DruidActionBarPager/logo.png" width="180" alt="DruidActionBarPager logo"></p>

<h1 align="center">Druid Action Bar Pager</h1>
<p align="center"><strong>Switch action-bar pages automatically with druid forms in WoW: Forever.</strong></p>

<div align="center">

[English](README.md) · [Español](docs/i18n/README.es.md) · [Français](docs/i18n/README.fr.md) · [Deutsch](docs/i18n/README.de.md) · [Italiano](docs/i18n/README.it.md) · [Português (Brasil)](docs/i18n/README.pt-BR.md) · [Polski](docs/i18n/README.pl.md) · [日本語](docs/i18n/README.ja.md) · [简体中文](docs/i18n/README.zh-Hans.md)

[![Release](https://img.shields.io/github/v/release/SeanShaffer88/DruidActionBarPager?label=release)](https://github.com/SeanShaffer88/DruidActionBarPager/releases/tag/v1.3.3) · [![Checks](https://github.com/SeanShaffer88/DruidActionBarPager/actions/workflows/package-addon-release.yml/badge.svg?branch=main)](https://github.com/SeanShaffer88/DruidActionBarPager/actions/workflows/package-addon-release.yml) · [![Game](https://img.shields.io/badge/WoW-Forever%201.60.1-blue)](DruidActionBarPager/README.md) · [![License](https://img.shields.io/badge/license-GPL--3.0-blue)](LICENSE)

[Download ZIP](https://github.com/SeanShaffer88/DruidActionBarPager/releases/download/v1.3.3/DruidActionBarPager-1.3.3.zip) · [Release notes](https://github.com/SeanShaffer88/DruidActionBarPager/releases/tag/v1.3.3) · [SHA-256](https://github.com/SeanShaffer88/DruidActionBarPager/releases/download/v1.3.3/SHA256SUMS.txt)

</div>

**Current release: 1.3.3.** Default pages: Bear 2, Cat 3, Moonkin 4. Version 1.3.3 lets configured EllesmereUI modifiers control the main bar while held; releasing them returns to the form page. Extra mirrored bars stay on the form page. See the [compatibility evidence](docs/compatibility.md) for tested simulations and unknown installed adapter versions; these are not in-client timing or taint tests.

The localized quick guides are machine-assisted and await native-language review. They do not imply a localized addon interface. The English documentation remains the detailed reference.

Switch action bar pages automatically when your druid changes form in WoW: Forever.

**On this page:** [Start here](#start-here) · [Guide](#help-and-reference)

## Start here

Download the add-on ZIP. Check the list below if you use a replacement action bar.

[Downloads](https://github.com/SeanShaffer88/DruidActionBarPager/releases)

## Install

Extract the `DruidActionBarPager` folder into
`World of Warcraft\_classic_beta_\Interface\AddOns\` and restart the game
(or `/reload` when updating an already-installed copy; a full client restart
registers new `Bindings.xml` entries), or install the zip from the latest
release the same way.

## Help and reference

<details>
<summary>Usage and troubleshooting</summary>

## TL;DR

**Automatic action bar paging for druid forms in WoW Forever** — by Malikor.
Switches your main action bar to a different page for each druid form
(Bear page 2, Cat page 3, Moonkin page 4 by default), works in combat, and
works with Blizzard's bars, EllesmereUI, Bartender4, ElvUI, Dominos, Neuron, and most other bar addons (including LibActionButton-based bars).

![DruidActionBarPager logo](DruidActionBarPager/logo.png)

## Layout

| Path | What it is |
| --- | --- |
| `DruidActionBarPager/` | The addon: Lua source, `DruidActionBarPager.toc`, icon and logo, plus its README, FEATURES, DESCRIPTION and CHANGELOG |

The player guide is in [DruidActionBarPager/README.md](DruidActionBarPager/README.md);
the full feature list is in [DruidActionBarPager/FEATURES.md](DruidActionBarPager/FEATURES.md);
store-listing copy is in [DruidActionBarPager/DESCRIPTION.md](DruidActionBarPager/DESCRIPTION.md);
what changed is in [DruidActionBarPager/CHANGELOG.md](DruidActionBarPager/CHANGELOG.md).

## License

Copyright © 2026 Malikor. Released under the GNU General Public
License v3.0 — see `LICENSE`.

</details>
