<img src="./src/qml/icons/app.svg" width="96" alt="">

# Fake Flash Finder

![Fake Flash Finder: choosing a drive to test](./img/1-drive.png)

## Install

```bash
curl -sSL https://raw.githubusercontent.com/PandaWood/fake-flash-finder/main/install.sh | bash
```

On Debian distros installs the `.deb`, and on Arch distros it builds the `PKGBUILD`. These are the only 2 I can test on. Either way it installs **F3** as well. Other distros are covered in [INSTALL](./INSTALL).

## Purpose

Fake Flash Finder checks whether a USB drive or memory card holds as much as it says.

Fake drives are cheap, and even sold in places like Amazon. The drive might report 64GB but only have 8GB (the firmware can be set to lie). But it's worse than that; it might do anything the scammer thought of to keep it secret... like silently discard any data after 8GB. You might only find this out after your files are gone. 

See the Tom's Hardware article on this subject: [New Freeware Detects Fake USB Drives with Inflated Capacity](https://www.tomshardware.com/news/new-freeware-detects-fake-usb-drives-with-inflated-capacity).

## Instructions

Plug the drive in, pick it from the list, and the app will test the drive and tell you whether it's genuine and how much data it holds. If it's fake, the app helps make the drive safe to use.

<table>
  <tr>
    <td><img src="./img/2-test.png" width="260" alt="Step 2: choose a quick probe or full test"></td>
    <td><img src="./img/3-run.png" width="260" alt="Step 3: the drive being tested"></td>
    <td><img src="./img/4-result.png" width="260" alt="Step 4: the result, here a fake drive ☹️"></td>
  </tr>
  <tr>
    <td align="center">2. Choose a test</td>
    <td align="center">3. Wait while it runs</td>
    <td align="center">4. Despair or rejoice</td>
  </tr>
</table>

## What's new compared with F3 Qt

Fake Flash Finder is based on [F3 Qt](https://github.com/zwpwjwtz/f3-qt), with a new interface and a slightly safer way of running the tests.

- **No need to run app as root** : `Fake Flash Finder` runs as you, and elevates only for the steps that need it ie direct access to the drive
- **Can't pick the wrong disk** : Pick from a list of USB drives and memory cards only, which updates as you plug them in
- **Step-wise test** : 4 steps: drive, test, run and results. Choose a quick probe (minutes) or a full test
- **Clear results** Claimed and actual capacity side by side, and a report to copy and send to the seller as proof. Tell him you used `Fake Flash Finder` - he probably won't care
- **Fits your desktop** Light and dark themes and a layout that scales with your system font. This was the main reason I started this project, to be honest, as my font sizes in KDE are all carefully configured and the original app was hard-coded to ignore all of it

## Under the Hood

**Fake Flash Finder** is basically a front end or interface. The actual work (or drive testing) is done by the 
[F3 library](https://github.com/AltraMayor/f3) by Michel Machado.

What I rewrote (AI helped) is QML and C++ that combine to do things like picking the drive, mounting drives and making sense of the F3 output. I also added tests which run against fake versions of the F3 tools.

The app runs the F3 tools: `f3probe`, `f3write`, `f3read` and `f3fix` as commands and turns their output into the results you see. There's a risk that if F3 is updated and changes the output, this app will have to be updated to match, but it's a compromise that I think is justifiable.

Fake Flash Finder is written in C++ and Qt Quick for Linux.

PS it also uses the command `lsblk` to list drives, `udisksctl` to mount them, and `pkexec` for the password prompt. 

Build instructions are in [INSTALL](./INSTALL).

## Credit
This interface was a rewrite based on `F3 Qt` by Tianze Wang. 
Licensed under the GNU GPLv3, see [LICENSE](./LICENSE). 

## PPS Backup anyway
Still, back up anything super important before testing a drive.
