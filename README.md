<p align="center"><img src="icon.png" width="128" alt=""></p>

<h1 align="center">The Desolate Hope</h1>

*The Desolate Hope* (2012) by Scott Cawthon is a role-playing game with platforms: Coffee, a small
robot, helps the computers of an abandoned station against a virus. This runs the Windows version on
Linux with Wine.

- [What you need](#what-you-need)
- [NixOS](#nixos) · [Debian, Ubuntu, Mint](#debian-ubuntu-mint) · [Fedora](#fedora) ·
  [Arch](#arch) · [Other Linux](#other-linux) · [Windows](#windows) · [macOS](#macos)
- [Playing](#playing)
- [How it works](#how-it-works)
- [If something doesn't work](#if-something-doesnt-work)
- [Licenses](#licenses)

## What you need

The game itself, `The Desolate Hope.7z`. It is not in the git repository; the zip version of this
project has it, unpacked, in the folder `Game`.

| File | SHA-256 |
| --- | --- |
| `The Desolate Hope.exe` | `ddfb18bb5256bf807b301b375630a7039a8c41f6ecccc2d84d76366e8eb9a0df` |

Also about 0.8 GB of disk space. The graphics card needs a driver with Vulkan 1.3; everything from
about the last ten years has one.

## NixOS

To just try it, without installing anything on your system (needs flakes turned on):

```sh
nix run github:KaleniG/the-desolate-hope -- install ~/Downloads/"The Desolate Hope.7z"
nix run github:KaleniG/the-desolate-hope
```

To install it, add the flake and turn it on:

```nix
# flake.nix
inputs.the-desolate-hope = {
  url = "github:KaleniG/the-desolate-hope";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

```nix
# NixOS configuration
imports = [ inputs.the-desolate-hope.nixosModules.default ];
programs.the-desolate-hope.enable = true;
hardware.graphics.enable32Bit = true;  # the game is a 32-bit program
```

or, with Home Manager:

```nix
imports = [ inputs.the-desolate-hope.homeManagerModules.default ];
programs.the-desolate-hope.enable = true;
```

Rebuild, then install the game itself once:

```sh
the-desolate-hope install ~/Downloads/"The Desolate Hope.7z"
```

After that, *The Desolate Hope* is in your app menu.

From the zip, without GitHub: `url = "path:/where/you/unpacked/it";`, or `nix run path:. -- install`
and then `nix run path:.` in the unpacked folder.

Options, with their defaults:

```nix
programs.the-desolate-hope = {
  gameFolder = null;  # where the game goes; e.g. "$HOME/Games/TheDesolateHope"
                      # null: ~/.local/share/the-desolate-hope
  package = …;        # the launcher itself
};
```

There is also `overlays.default`, which adds `pkgs.the-desolate-hope`.

## Debian, Ubuntu, Mint

```sh
sudo dpkg --add-architecture i386 && sudo apt update
sudo apt install wine wine32:i386 7zip xdotool gcc libx11-dev libxrandr-dev mesa-vulkan-drivers:i386 curl
```

Then, in the folder with this README:

```sh
./the-desolate-hope install    # with the file or a folder behind it, if it is somewhere else
./the-desolate-hope menu       # adds it to your app menu
./the-desolate-hope            # starts it
```

## Fedora

```sh
sudo dnf install wine 7zip xdotool gcc libX11-devel libXrandr-devel mesa-vulkan-drivers.i686 curl
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Arch

```sh
sudo pacman -S wine 7zip xdotool gcc libx11 libxrandr lib32-vulkan-icd-loader curl
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Other Linux

Install Wine 10 or newer with support for 32-bit programs, and `7z` (or `bsdtar`) for the archive,
`xdotool`, `gcc` with the headers of X11, a 32-bit Vulkan driver. Then use the same three commands
as for [Debian](#debian-ubuntu-mint).

## Windows

The script isn't for it. Unpack the file and start `The Desolate Hope.exe`. Not tested here.

## macOS

[CrossOver](https://www.codeweavers.com/crossover) may run it, with the same steps as on Windows.
Not tested here.

## Playing

The game explains its keys as you go. Escape or Alt + F4 leaves the game.

All commands:

```
the-desolate-hope                  start the game
the-desolate-hope install [FILE]   set everything up
the-desolate-hope menu             add the game to the app menu (not needed on NixOS)
the-desolate-hope status           show what is installed where
```

Everything, also your progress, is in `~/.local/share/the-desolate-hope`; to keep it somewhere else,
set `THEDESOLATEHOPE_DIR` to that folder, or `gameFolder` on [NixOS](#nixos). To remove everything,
delete that folder and, if you used `menu`, also
`~/.local/share/applications/the-desolate-hope.desktop` and
`~/.local/share/icons/hicolor/256x256/apps/the-desolate-hope.png`.

## How it works

The game gets a Wine folder of its own. It is not changed in any way.

**DXVK.** With Wine's own Direct3D 9, the lower half of the picture stays black in games made with
this engine. [DXVK](https://github.com/doitsujin/dxvk) draws it right. The Nix package brings it;
elsewhere, `install` downloads it.

**Full screen.** The game switches the screen to a small resolution. With Wine's setting
`EmulateModeset`, Wine enlarges the picture instead, and the real screen stays as it is.

**The black bars.** White pieces of the game's window can stay beside the picture. `bars.c`, a small
program, paints them black a few times while the game starts.

**While it starts,** the game shows a small window and white areas before its picture. `cover.c`, a
small program, keeps the screen black until the picture is there.

Tested in December 2026 with Wine 11.21 on NixOS with GNOME. The other systems are not tested.

## If something doesn't work

- **"the game is already open", but it isn't:** something of Wine is still running;
  `WINEPREFIX=~/.local/share/the-desolate-hope/wine wineserver -k` ends it.
- **To see what Wine says:** start it from a terminal with `WINEDEBUG=` in front; the messages are then
  in `wine.log` in the game's folder.

## Licenses

- The script, the Nix files and this text: [MIT](LICENSE).
- The game and its pictures, including the one in `icon.png`: © Scott Cawthon. This project has nothing to do
  with them. Please don't upload the game here or ask for it in the issues.
- DXVK: [zlib license](https://github.com/doitsujin/dxvk/blob/master/LICENSE), by its authors.

`./make-zip "The Desolate Hope.7z"` packs this project together with the game into a zip in `dist/`, or in the
folder you name behind it, for your own computers (needs `zip` and `7z`).
