# Dinstaller Live
Custom archiso profile to create Dinstaller installation ISO.

# Build the iso
Add [chaotic-aur](https://aur.chaotic.cx/docs) repository.
```
pacman -S archiso
mkarchiso -v -r -w /path/to/work_dir -o /path/to/out_dir /path/to/dinstaller-live/
example: mkarchiso -v -r -w /tmp/dinstalleriso-tmp -o ~/out_dir ~/dinstaller-live
```
