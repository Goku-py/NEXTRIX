# NEXTRIX Brand Identity

Original identity for **NEXTRIX - Windows Configuration Playbook**: an angular
geometric **N** monogram in metallic silver and electric blue. The artwork is
original; no third-party logo, wallpaper, type or asset was copied.

## Palette

| Token | Hex | Use |
|---|---|---|
| MIDNIGHT_NAVY | `#0E1117` | Primary surface, icon background centre |
| DEEP_NAVY | `#080D1A` | Separator stroke, depth, icon edge |
| ELECTRIC_BLUE | `#0A84FF` | Primary accent, diagonal of the N |
| ICE_BLUE | `#3AB0FF` | Light ribbons, highlights, accents |
| SILVER | `#E6EAF2` | Wordmark, metallic stems |
| MUTED_GREY | `#8793A5` | Subtitle, secondary text |

Derived tints/shades used only inside gradients (consistent with the six above):
`#FFFFFF`, `#AEB9CC`, `#0066D6`, `#141B26`, `#2A3446`, `#5A6678`, `#05080F`.

## Source files (authoritative, editable)

```text
branding/source/
  nextrix-mark.svg              symbol only
  nextrix-wordmark.svg          symbol + NEXTRIX
  nextrix-lockup.svg            full lockup, dark backgrounds
  nextrix-lockup-light.svg      full lockup, light backgrounds
  nextrix-monochrome-white.svg  one-colour white lockup
  nextrix-monochrome-black.svg  one-colour black lockup
  nextrix-icon.svg              rounded-square app icon
  nextrix-wallpaper.svg         3840x2160 wallpaper
  nextrix-banner.svg            1600x400 independent banner crop
```

Generated files live in `branding/exports/` and must not be edited by hand.

## Exported assets

| File | Size | Background |
|---|---|---|
| `exports/logo/nextrix-mark-512.png` | 512x512 | transparent |
| `exports/logo/nextrix-mark-128.png` | 128x128 | transparent |
| `exports/logo/nextrix-mark-64.png` | 64x64 | transparent |
| `exports/logo/nextrix-mark-32.png` | 32x32 | transparent |
| `exports/logo/nextrix-icon.png` | 512x512 | rounded navy square |
| `exports/logo/nextrix-icon-256.png` | 256x256 | rounded navy square |
| `exports/logo/nextrix-wordmark.png` | 864x256 | transparent |
| `exports/logo/nextrix-logo-dark.png` | 1104x344 | transparent |
| `exports/logo/nextrix-logo-light.png` | 1104x344 | transparent |
| `exports/logo/nextrix-logo-mono.png` | 1104x344 | transparent |
| `exports/logo/nextrix-logo-mono-black.png` | 1104x344 | transparent |
| `exports/wallpaper/nextrix-wallpaper-4k.png` | 3840x2160 | opaque |
| `exports/wallpaper/nextrix-wallpaper-1080p.png` | 1920x1080 | opaque |
| `exports/wallpaper/nextrix-banner-1600x400.png` | 1600x400 | opaque |

Wordmark/lockup PNGs keep equal transparent margins, so they can be placed on
any background and scaled unchanged. The 1080p wallpaper is a high-quality
downscale of the 4K source; the 4K file is the master.

## AME Wizard compatibility

Verified against the official Amelabs documentation (configuration and
verification pages) and the generated playbook schema:

- **`playbook.png` is the only supported branding hook.** AME expects a PNG
  **256 px wide** at the **playbook root**. `tools/Invoke-NxBuild.ps1` copies
  `nextrix-icon-256.png` to `playbook/playbook.png`; the packager copies it into
  the release staging tree and `SHA256SUMS.txt` covers it.
- `playbook.conf` has **no** logo, wallpaper, banner or background property.
  No such property was invented. Wallpaper and banner remain independent brand
  assets and are not referenced by the playbook.
- No asset is placed in `Executables/` or in the rollback journal.

## Regeneration

The renderer uses the already-installed Chrome/Edge headless screenshot mode.
It installs nothing, downloads nothing, and requires no Node.js or package
manager.

```powershell
powershell.exe -NoProfile -File tools\Invoke-NxBrandExport.ps1
powershell.exe -NoProfile -File tools\New-NxPackage.ps1 -Version <version>
```

`Invoke-NxBrandExport.ps1` renders every SVG, resizes the small marks, and
fails if a dimension or a required transparent corner is wrong. Visual checks:
32/64/128/512 px legibility, light and dark lockup contrast, no clipping, no
unexpected edges, and 16:9 wallpaper framing.

## Design intent

The N is built from three straight strokes: silver stems for structure, a blue
diagonal for motion and configuration flow, and a thin ice-blue rail for
precision. The icon adds the navy rounded square and a restrained blue glow.
The wallpaper keeps the left side quiet for real desktop icons and puts the
ribbons, grid and faint N watermark on the right, so it frames content instead
of competing with it.
