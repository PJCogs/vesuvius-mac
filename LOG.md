# Log

## 2026-11-27 — first setup attempt (drafted by Claude)

Machine: MacBook Pro M5, macOS 27, Homebrew present, `uv` present.
Repository: ScrollPrize/villa cloned to `~/Projects/villa`.

**Step:** the ink-detection tutorial's setup command, `uv sync --extra models`, in `villa/vesuvius`.

**Result:** failed while building `vc-reader` (a C++ package in the same repository). CMake stopped at `find_package(nlohmann_json)`: the JSON library is not installed. Full text in `errors/001-vc-reader-nlohmann-json.txt`.

**Cause:** `uv` installs Python packages only. The `models` extra builds two C++ packages from source (`vc-reader` and `volume-cartographer`), which need system libraries from Homebrew. `volume-cartographer/README.md` says so, and `volume-cartographer/scripts/build_macos.sh` holds the list of Homebrew packages. The tutorial page does not mention any of this for macOS.

**Assessment:** not a defect in the code. It is a gap in the tutorial for Mac users. Worth recording for the walkthrough; not a pull request on its own.

**Next:** install the Homebrew packages, rerun, and screenshot the result.
