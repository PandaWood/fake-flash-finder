# Fake tools for UI testing

Stand-ins for `lsblk`, `udisksctl`, `pkexec` and the f3 programs, so every
screen of the app can be exercised without a real (or counterfeit) drive and
without root. Nothing here touches real block devices.

```sh
F3QT_TOOL_DIR=$PWD/tests/fake-tools ./build/fake-flash-finder
```

Environment knobs (all optional):

| Variable            | Effect                                                         |
|---------------------|----------------------------------------------------------------|
| `FAKE_DRIVES`       | `0` hides the fake USB drive (empty state); default `1`        |
| `FAKE_VERDICT`      | f3probe result: `counterfeit` (default), `genuine`, `damaged`  |
| `FAKE_LOST`         | `1` makes f3read report lost data                              |
| `FAKE_SECONDS`      | Duration of each simulated step, default `8`                   |
| `FAKE_PKEXEC_DENY`  | `1` simulates dismissing the password prompt                   |
| `FAKE_SERIAL`       | Serial number of the fake USB drive, default `FAKE0001`; change it to simulate swapping the drive |
| `FAKE_ROOT`         | Where the fake mount point lives, default `$XDG_RUNTIME_DIR/f3qt-fake` |
