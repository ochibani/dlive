# Distro Installer Live
Custom archiso profile to create [`Dinstaller`](https://github.com/ochibani/dinstaller/tree/immutable) live/installation ISO.

# Build the iso
```
pacman -S archiso
./fetch-dinstaller.sh
mkarchiso -v -r -w /path/to/work_dir -o /path/to/out_dir /path/to/dlive/
example: mkarchiso -v -r -w /tmp/dinstalleriso-tmp -o ~/out_dir ~/dlive
```

`fetch-dinstaller.sh` downloads the pinned Dinstaller release into
`airootfs/usr/local/bin/dinstaller` and verifies its SHA-256 checksum.
The pin lives in `dinstaller-release.env` and is updated automatically by the
GitHub Actions workflow. On the `immutable` branch the script automatically
selects the immutable AppImage (or pass `--variant immutable` explicitly).
