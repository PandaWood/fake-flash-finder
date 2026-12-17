<img src="./src/qml/icons/app.svg" width="96" alt="">

# Fake Flash Finder

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./img/1-drive-dark.png">
  <img src="./img/1-drive.png" alt="Fake Flash Finder: choosing a drive to test">
</picture>

## Install

```bash
curl -sSL https://raw.githubusercontent.com/PandaWood/fake-flash-finder/main/install.sh | bash
```

On Debian distros, this installs the `.deb`, and on Arch distros it builds the `PKGBUILD`. These are the only 2 that I can test. Either way, it installs **F3** tools as well. Other distros are covered in [INSTALL](./INSTALL).

## Purpose

Fake Flash Finder checks whether a USB drive or memory card holds as much as it says.

Fake drives are cheap, and even sold in places like Amazon. The drive might report 64GB but only have 8GB (the firmware can be set to lie). But it's worse than that; it might do anything the scammer thought of to keep it secret... like silently discard any data after 8GB. You might only find this out after your files are gone. 

See the Tom's Hardware article on this subject: [New Freeware Detects Fake USB Drives with Inflated Capacity](https://www.tomshardware.com/news/new-freeware-detects-fake-usb-drives-with-inflated-capacity).

## Instructions

Plug the drive in, pick it from the list, and the app will test the drive and tell you whether it's genuine and how much data it holds. If it's fake, the app helps make the drive safe to use.

<table>
  <tr>
    <td><picture>
      <source media="(prefers-color-scheme: dark)" srcset="./img/2-test-dark.png">
      <img src="./img/2-test.png" width="260" alt="Step 2: choose a quick probe or full test">
    </picture></td>
    <td><picture>
      <source media="(prefers-color-scheme: dark)" srcset="./img/3-run-dark.png">
      <img src="./img/3-run.png" width="260" alt="Step 3: the drive being tested">
    </picture></td>
    <td><picture>
      <source media="(prefers-color-scheme: dark)" srcset="./img/4-result-dark.png">
      <img src="./img/4-result.png" width="260" alt="Step 4: the result, here a fake drive ☹️">
    </picture></td>
  </tr>
  <tr>
    <td align="center">2. Choose a test</td>
    <td align="center">3. Wait while it runs</td>
    <td align="center">4. Despair or rejoice</td>
  </tr>
</table>

## What's new compared with F3 Qt

Fake Flash Finder is based on [F3 Qt](https://github.com/zwpwjwtz/f3-qt), with a revised interface and a slightly safer way of running.

- **No need to run app as root** - `Fake Flash Finder` runs as you, and elevates only for the steps that need it ie direct access to the drive
- **Avoiding the wrong disk** - Pick from a list of USB drives and memory cards only - which updates as you plug them in
- **Step-wise test** - 4 steps: drive, test, run and results. Choose a quick probe (minutes) or a full test
- **Clear results** - Actual and claimed capacity side by side, and a report to copy and send to the seller as proof. Tell the seller you used `Fake Flash Finder`... he probably won't care
- **Fits your desktop** - Light and dark themes and a layout that scales with your system font. This was the main reason I started this project, to be honest, as my font sizes in KDE are all carefully configured and the original app was hard-coded to ignore all of it

## Under the Hood

**Fake Flash Finder** is basically a front-end or user interface to the F3 tools. The actual work (ie drive testing) is done by the [F3 Tools](https://github.com/AltraMayor/f3) by Michel Machado.

What I rewrote (AI helped) is the QML and C++ that handle user interface logic like selecting the drive, mounting it and making sense of the F3 tool output. I also added tests that run against mocked versions of the F3 and system tools.

Doing this, there is a risk that when F3 updates that it might change the output format, then this app will have to be updated to match... but it's a compromise that I think is justifiable.

Fake Flash Finder is written in C++ and [Qt Quick](https://wiki.qt.io/Qt_Quick) for Linux.

Build instructions are in [INSTALL](./INSTALL).

## Credit
This interface was a rewrite based on `F3 Qt` by Tianze Wang. 
Licensed under the GNU GPLv3, see [LICENSE](./LICENSE). 

## PS Backup anyway
Still, back up anything super important before testing a drive.
