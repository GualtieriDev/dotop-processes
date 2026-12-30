# Extra column

A module for [dotop](https://github.com/GualtieriDev/dotop), the process monitor for the Windows terminal. One more column in the list, to sort it by disk, GPU memory, NPU, connections, threads or handles.

**To install it,** open dotop, press `S`, choose *Available modules* and then *Extra column*. Nothing has to be downloaded from here.

**The columns:** read and written, GPU memory, NPU, connections, threads or handles. There is one at a time: choose it in Settings, in *Extra column*. Sort by it with a click on its title.

If the PC does not have what the column needs, it says so. Some processes of Windows do not let anybody read them without administrator rights, and their cell is empty.

It runs on 64-bit Windows 10 and 11, without administrator rights or telemetry.

## Build
```powershell
cargo test
.\try.cmd C:\path\to\dotop.exe
```
See [CONTRIBUTING.md](CONTRIBUTING.md) to work on it.

## License
Copyright © 2026 Exequiel Gualtieri. [AGPL-3.0-only](LICENSE), with the additional terms in [NOTICE](NOTICE).
