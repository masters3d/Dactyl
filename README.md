# Dactyl CC Keyboard

A Dactyl-like, 3D-printable keyboard generator written in Swift. The design takes inspiration from
the [Dactyl](https://github.com/adereth/dactyl-keyboard) and
[Dactyl Manuform](https://github.com/abstracthat/dactyl-manuform) keyboards. Major thanks to
Matthew Adereth and Tom Short for their work.

The Dactyl CC is similar in feel to the Kinesis Advantage 2. For a smaller version, see
[Dactyl CC Mini](https://github.com/mjohns/dactyl-cc-mini).

For keyboard assembly, see the [build guide](guide/README.md). Any Dactyl build guide should also
work, such as [this guide](https://medium.com/swlh/complete-idiot-guide-for-building-a-dactyl-manuform-keyboard-53454845b065).

![Dactyl CC keyboard](https://imgur.com/CUbPLZC.jpg)

## Requirements

Swift 6.4 or newer on Linux, or Xcode 27 on macOS. The package has no external dependencies.

## Build and run

```sh
swift build -c release
swift run -c release dactyl -o out
swift run -c release dactyl --thumb-cluster manuform --caps -o out
swift run -c release dactyl --bowl level-pinky --thumb-cluster five-keys -o out
swift run -c release dactyl layouts
swift run -c release dactyl help
```

The generator writes OpenSCAD (`.scad`) files to the selected output directory. You can export
those files to STL using OpenSCAD.

| Command | What it does |
| --- | --- |
| `dactyl [generate] [options]` | Generate the case models. The output directory defaults to `.`. |
| `dactyl verify <dir> [options]` | Compare generated files with files in a directory. |
| `dactyl digest [options] [--check <manifest>]` | Print or check SHA-256 digests of generated files. |
| `dactyl list [options]` | List the files that would be generated. |
| `dactyl check [options]` | Check for intersecting walls, misplaced keys, and switch-fit problems. |
| `dactyl layouts` | List available bowls and thumb clusters. |

Options:

* `--thumb-cluster dactyl|manuform` selects a built-in thumb cluster.
* `--caps` adds key caps to the models.
* `--test-keys` generates a model containing test keys.
* `--no-intermediate` skips intermediate validation models.
* `--bowl <name>` and `--thumb-cluster <name>` select other available layouts.
* `--only a,b` limits generation, verification, or digesting to selected files.

## Customize a layout

A `KeyboardLayout` describes the bowl columns, thumb cluster, and their placement:

```swift
var layout = KeyboardLayout.classic
layout.bowl[column: "pinky"].height = .level(with: "ring")
layout.bowl[column: "outer pinky"].height = .level(with: "pinky")
layout.thumbCluster = ThumbClusterLayout(
    anchor: ThumbClusterLayout.manuform.anchor,
    keys: .columns([ThumbColumn(0, 19), ThumbColumn(0, 19), ThumbColumn(-9.5)])
)

print(layout.geometryProblems())
let output = DactylGenerator(options: DactylOptions(layout: layout)).generate()
```

To add a command-line layout, add a `LayoutPreset` in
`Sources/DactylCC/Layout/Presets.swift`. The layout tests check that every preset builds a valid
case.

## Swift package structure

* `ScadKit` provides OpenSCAD shapes and serialization.
* `KeyGeometry` provides keys, transforms, switches, caps, and connectors.
* `DactylCC` defines keyboard layouts and builds the case geometry.
* `DactylCLI` and `dactyl` provide the command-line interface.

Run `swift test` for unit tests, layout validity checks, and physical key-position checks with a
0.05 mm tolerance. The generated default layout is checked by its geometry, not by serialized
OpenSCAD text or mesh triangulation.

CI runs the Swift build and tests on Linux as the primary check, with best-effort macOS coverage.

## Hardware and design

The external holder cutout is designed for loligagger's external holder:

* [Promicro V1](https://dactyl.siskam.link/loligagger-external-holder-promicro-v1.stl)
* [Promicro V2](https://dactyl.siskam.link/loligagger-external-holder-promicro-v2.stl)
* [Elite-C V1](https://dactyl.siskam.link/loligagger-external-holder-elite-c-v1.stl)

![Dactyl CC keyboard](https://imgur.com/IP2UYYA.jpg)
![Dactyl CC keyboard](https://imgur.com/LvZQUT4.jpg)
![Dactyl CC keyboard](https://imgur.com/0AYtoey.jpg)

See [other images](https://imgur.com/a/jBbUXNx).
