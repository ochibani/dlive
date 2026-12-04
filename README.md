# Distro Installer Live
Custom archiso profile to create [`Dinstaller`](https://github.com/ochibani/dinstaller/tree/immutable) live/installation ISO.

# Build the iso
```
pacman -S archiso
mkarchiso -v -r -w /path/to/work_dir -o /path/to/out_dir /path/to/dlive/
example: mkarchiso -v -r -w /tmp/dinstalleriso-tmp -o ~/out_dir ~/dlive
```
