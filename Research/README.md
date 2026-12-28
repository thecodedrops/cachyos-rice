### Issues (Bugs or Warnings)
-  (Warning) `KeepAwakeControl` at `@Console/Views/Console.qml[184:13]`: Binding loop detected for property "active".

***
### Improvements

#### Restructure into domain-driven directories
Instead of everything (i.e. Services, Views etc.) being always shared, move towards modules (directories) that are mostly standalone - keeping views and related services close to each other.
> Use of Core or Shared modules can still cater for abstract dependencies that play a role across the whole project.

#### Process management
The shell launches many processes - some of which stay alive in the background (e.g. `swaybg`).
**Goal**: Clearer visualization, monitoring and tracking of processes managed by the shell, with ability to stop/pause/start on demand.
> E.g. Changing a wallpaper would require stopping/killing the ongoing `swaybg` process, and starting a new one.

- Keep track of running processes as reference objects.
- Visualize processes running under the shell.
- Stop/Pause/Start specific processes on demand.

#### Toast System
Needs rework. Right now it's too tightly coupled with the toast content.
**Proposal:** Toasts are pushed via events with the component that should be rendered.

#### Screenshot utility
Currently works as basic process that allows:
- Region selection, Full screen
- Load clipboard into `satty` (if it's an image)

**Improvement:** Allow mode selection on top of screenshot to clipboard.
- Do nothing (clipboard only)
- Clipboard + save to folder
- Clipboard + open in `satty`
- (Optional) Clipboard + save to folder + open in `satty`

Reference: [202611221603 - Screenshot of active windows](202611221603%20-%20Screenshot%20of%20active%20windows.md)

#### Screen Recording
`gpu-screen-recorder` is already a good command-line tool with `gpu-screen-recorder-ui` being just a GUI on top.

- Call `gpu-screen-recorder` from the shell for built-in screen recording capabilities.
	- Toast to inform recording starting
	- Configurable (in shell, not constants) whether toast should be sticky (stay on screen during recording)
	- Toast to inform recording ended and where it was saved.

#### Wallpaper Selector
Changing / choosing a wallpaper, and theme in the future.
**Dependencies**: Persistent configuration storage problem (via files or database).

- Closest to desired approach: [Wallpaper Picker (By Dhruv Sharma)](gh-dhrruvsharma-shell-wallpaper-picker.webp) with the following changes:
	- Carousel with 5-7 cards shown at a time, and rest is hidden.
		- Navigation by keyboard or mouse (carousel left and right buttons)
		- Current selection is always the middle card
		- Leftward and rightward cards are smaller and fading
		- Keep the overlap and shadow between cards
		- Consider how symmetry should adjust for less than 5-7 cards
	- Live preview immediately applying wallpaper when navigated to
		- Wallpaper transition similar to transitions in [Tsugumori (Reddit)](https://www.reddit.com/r/unixporn/s/nRMesZJuiy)
			- Overlay block color slide, followed by new wallpaper reveal
		- Cache true active setup to revert back to on exit
		- Persist choices
- Future: Add theme previews and selection to the tool.

#### Battery Profiles
Currently only showing performance modes a big block buttons.
- Should shift to more details about the battery
	- Up-time since last shutdown / reboot
	- CPU and RAM usage
	- (Needs some research)
- Change performance profile switcher to smaller almost tab-like switch

***
### Ideation Corner

#### Floating Panels / Single Panel
The shell right now opens as a single panel with widgets, the main view-port and the footer row (for navigation).   
[202611242052 - Floating console panels](202611242052%20-%20Floating%20console%20panels)

- Consider having floating panels as a customization option in `Constants`.
	- Likely most easily done with different code files altogether for each view.
	- Challenge would lie in sharing the navigation context to avoid code duplication.
		- Possibly having a `ConsoleContext` that manages state can solve this.

#### Status Bar
The shell was not built to have a status bar - but the document below proposes an approach for the future.   
[202611251121 - Status Bar with floating consoles](202611251121%20-%20Status%20Bar%20with%20floating%20consoles.md)

#### Fancy Buttons
Current `clickables` have a simple color animation whereby the background, text and border colors change on state change.
**Proposal**: Sweep effect on state change.

- Background color slides in from a side (configurable).
- Border color changes in parallel throughout animation.
- Text could change at the end or towards the end for dramatic effect.
	- Optional: Text fades out early and fades back in with new color towards the end.

Might be interesting to try those out in Figma.

#### Keep Awake Control - Rotating icon only
Not planning to do that now, but good to keep the code on hand.
```qml
contentItem.transform: Rotation {
	origin.x: keepawake.contentItem.width / 2
	origin.y: keepawake.contentItem.height / 2
	
	angle: inhibitor.enabled ? 270 : 0

	Behavior on angle { 
		RotationAnimation { 
			id: anim_rotation 
			duration: Constants.animation_duration 
			easing.type: Easing.InOutQuad 
		} 
	}
}
```

***
### Guides
#### `Distrobox`: Simulate a Linux distribution in a sandbox environment
```bash
## Creating an Arch Linux box
mkdir -p /tmp/arch-box
distrobox create --image archlinux:latest --name arch-sandbox --home /tmp/arch-box

## Creating a CachyOS box
mkdir -p /tmp/cachy-box
distrobox create --image docker.io/cachyos/distrobox:latest --name cachy-sandbox --home /tmp/cachy-box

## Entering a box
distrobox enter cachy-sandbox

## From there use the terminal to treat it as a classic Linux installation
```

#### `Nix`: Using flakes as sandbox
The goal is to have a means of installing applications in a portable fashion, such that an application can be completely removed leaving no leftover files, configurations or any other form of dangling / orphan items.

> Notes:
> * Adding the current user to `nix users` allows it to communicate with the `nix-daemon`
> * Logout or reboot is required so terminal session picks up the new `nix-users` group and loads `/etc/profile.d/nix.sh` into `PATH`.
> * In case of **GPU or OpenGL ES error** when launching `nix run` on CachyOS, ephemeral `nixGL` commands can be used based on GPU brand to avoid installing anything permanently.

##### Installation and dependencies (as per current system)
```
Package (24)                             New Version   Net Change  Download Size

cachyos-extra-znver4/aws-c-auth          1.0.0-1.1       0.36 MiB       0.10 MiB
cachyos-extra-znver4/aws-c-cal           1.0.0-2.1       0.15 MiB       0.04 MiB
cachyos-extra-znver4/aws-c-common        1.0.2-1.1       0.99 MiB       0.22 MiB
cachyos-extra-znver4/aws-c-compression   1.0.0-1.1       0.03 MiB       0.01 MiB
cachyos-extra-znver4/aws-c-event-stream  1.0.0-1.1       0.16 MiB       0.04 MiB
cachyos-extra-znver4/aws-c-http          1.0.0-1.1       0.62 MiB       0.19 MiB
cachyos-extra-znver4/aws-c-io            1.0.0-1.1       0.57 MiB       0.15 MiB
cachyos-extra-znver4/aws-c-mqtt          1.0.0-1.1       0.62 MiB       0.18 MiB
cachyos-extra-znver4/aws-c-s3            1.3.0-1.1       0.46 MiB       0.15 MiB
cachyos-extra-znver4/aws-c-sdkutils      1.0.0-1.1       0.16 MiB       0.06 MiB
cachyos-extra-znver4/aws-checksums       1.0.1-1.1       0.16 MiB       0.09 MiB
cachyos-extra-znver4/aws-crt-cpp         0.43.8-1.1      1.62 MiB       0.35 MiB
cachyos-extra-znver4/editline            2.1.0-1.1       0.09 MiB       0.04 MiB
cachyos-extra-znver4/hwloc               2.16.0-1.1      1.90 MiB       0.63 MiB
cachyos-extra-znver4/libblake3           1.8.7-1.1       0.11 MiB       0.03 MiB
cachyos-extra-znver4/libcpuid            0.8.2-1.1       0.43 MiB       0.12 MiB
cachyos-extra-znver4/libgit2             1:1.9.7-2.1     3.65 MiB       1.19 MiB
cachyos-extra-znver4/llhttp              9.3.1-1.1       0.11 MiB       0.03 MiB
cachyos-extra-znver4/lowdown             3.2.1-1.1       2.09 MiB       0.46 MiB
extra/nix-busybox                        1.37.0-1        1.24 MiB       0.67 MiB
extra/nlohmann-json                      3.12.0-3        1.02 MiB       0.15 MiB
cachyos-extra-znver4/onetbb              2023.2.0-1.1    2.21 MiB       0.45 MiB
cachyos-extra-znver4/s2n-tls             1.7.11-2.1      1.72 MiB       0.37 MiB
cachyos-extra-znver4/nix                 2.36.0-1.1     19.94 MiB       5.32 MiB

Total Download Size:   11.03 MiB
Total Installed Size:  40.42 MiB
```

##### Installing `nix` via `pacman` and configuring the system.
```bash
# Install the `nix` package: 
sudo pacman -S nix

# Add your user to the `nix-users` group.
# New versions may no longer require this (and group will not exist).
sudo usermod -aG nix-users $USER

# Enable and start the Nix daemon:
sudo systemctl enable --now nix-daemon.service
# Requires logout and log back in (or reboot).

# Verify Nix works:
nix --version
```

##### Enabling Flakes - E.g. Installing `Luciole`
```bash
# Enable nix-command and flakes for the user.
mkdir -p ~/.config/nix
echo "experimental-features = nix-command flakes" > ~/.config/nix/nix.conf
```
```bash
# Test Luciole directly from its flake without installing it.
nix run github:noctalia-dev/luciole

# (Optional) If you ever did install it persistently into your user profile with
# `nix profile install github:noctalia-dev/luciole`
# You can verify installed items anytime with `nix profile list`
```

##### Completely Remove Luciole (Zero App Leftovers)
```bash
# If installed into your profile, remove it first.
# Skip this if you only used `nix run`.
nix profile remove luciole
# If the package name differs, check `nix profile list`
# Pass the exact name or index number.

# Wipe Luciole and all its downloaded dependencies from `/nix/store`:
nix-collect-garbage -d

# Remove any runtime config or cache Luciole itself created in your home folder:
rm -rf ~/.config/luciole ~/.cache/luciole ~/.local/share/luciole

# At this point, Luciole and every dependency it pulled are 100% gone from your drive.
```

##### Completely Remove Nix Itself (Zero System Leftovers)
```bash
# Stop and disable the Nix daemon and socket:
sudo systemctl disable --now nix-daemon.service nix-daemon.socket

# Remove your user from the `nix-users` group:
sudo gpasswd -d $USER nix-users

# Uninstall the `nix` package via `pacman`
# This automatically removes
# - /etc/profile.d/nix.sh
# - systemd service files
# - sysusers/tmpfiles hooks
sudo pacman -Rns nix

# Delete `/nix` and any remaining system configurations.
# If you ever get a "Permission denied" error on read-only store files,
# Run `sudo chmod -R u+w /nix` first
sudo rm -rf /nix /etc/nix

# Delete all user-level Nix folders and symlinks in your home directory:
rm -rf ~/.config/nix ~/.cache/nix ~/.local/state/nix ~/.nix-profile ~/.nix-defexpr ~/.nix-channels

# Remove the `nix-users` group and any `nixbld` system users
# Just in case `pacman` left empty group/user entries behind).
sudo groupdel nix-users 2>/dev/null || true
for u in $(awk -F: '/^nixbld/ {print $1}' /etc/passwd); do sudo userdel "$u"; done
sudo groupdel nixbld 2>/dev/null || true

# Reload systemd and log out/back in.
# Shell environment clears the old `NIX_*` environment variables.
sudo systemctl daemon-reload
```

##### Troubleshooting
```bash
# `/nix` directory hasn't been initialized yet

# 1. Initialize /nix/store and the SQLite database:
sudo nix-store --init

# 2. Restart the Nix daemon so it picks up the newly created /nix directory:bash
sudo systemctl restart nix-daemon.socket nix-daemon.service

# 3. Run Luciole:bash
nix run github:noctalia-dev/luciole

# Why this might happem:
# When you installed nix via pacman, systemd-tmpfiles didn't trigger automatically before
# the daemon started, so /nix/store didn't exist yet for your user or the daemon to open.
```

#### Local AI Guides
