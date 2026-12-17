<?xml version="1.0" encoding="utf-8"?>
<!DOCTYPE TS>
<TS version="2.1" language="zh_CN">
<context>
    <name>ConfirmDialog</name>
    <message>
        <location filename="../qml/components/ConfirmDialog.qml" line="10"/>
        <source>Continue</source>
        <translation>继续</translation>
    </message>
    <message>
        <location filename="../qml/components/ConfirmDialog.qml" line="11"/>
        <source>Cancel</source>
        <translation>取消</translation>
    </message>
</context>
<context>
    <name>DriveCard</name>
    <message>
        <location filename="../qml/components/DriveCard.qml" line="20"/>
        <source>No filesystem</source>
        <translation>无文件系统</translation>
    </message>
    <message>
        <location filename="../qml/components/DriveCard.qml" line="71"/>
        <source>Memory card</source>
        <translation>存储卡</translation>
    </message>
    <message>
        <location filename="../qml/components/DriveCard.qml" line="71"/>
        <source>USB drive</source>
        <translation>U 盘</translation>
    </message>
    <message>
        <location filename="../qml/components/DriveCard.qml" line="73"/>
        <source>%1 (%2)</source>
        <translation>%1（%2）</translation>
    </message>
    <message>
        <location filename="../qml/components/DriveCard.qml" line="19"/>
        <source>Read-only</source>
        <translation>只读</translation>
    </message>
</context>
<context>
    <name>DrivePage</name>
    <message>
        <location filename="../qml/pages/DrivePage.qml" line="71"/>
        <source>Choose a drive to test</source>
        <translation>选择要测试的驱动器</translation>
    </message>
    <message>
        <location filename="../qml/pages/DrivePage.qml" line="77"/>
        <source>Only USB drives and memory cards are shown.</source>
        <translation>仅显示 U 盘和存储卡。</translation>
    </message>
    <message>
        <location filename="../qml/pages/DrivePage.qml" line="192"/>
        <source>Plug in a USB drive or memory card</source>
        <translation>请插入 U 盘或存储卡</translation>
    </message>
    <message>
        <location filename="../qml/pages/DrivePage.qml" line="204"/>
        <source>It will show up here within a few seconds</source>
        <translation>几秒钟内就会显示在这里</translation>
    </message>
    <message>
        <location filename="../qml/pages/DrivePage.qml" line="205"/>
        <source>The lsblk tool was not found. Install util-linux to detect drives.</source>
        <translation>未找到 lsblk 工具。请安装 util-linux 以检测驱动器。</translation>
    </message>
    <message>
        <location filename="../qml/pages/DrivePage.qml" line="221"/>
        <source>External disks only</source>
        <translation>仅限外部磁盘</translation>
    </message>
    <message>
        <location filename="../qml/pages/DrivePage.qml" line="222"/>
        <source>Internal disks are not listed, so they can&apos;t be picked by mistake.</source>
        <translation>内部磁盘不会列出，因此不会被误选。</translation>
    </message>
    <message>
        <location filename="../qml/pages/DrivePage.qml" line="226"/>
        <source>Files are kept</source>
        <translation>文件会保留</translation>
    </message>
    <message>
        <location filename="../qml/pages/DrivePage.qml" line="227"/>
        <source>Testing doesn&apos;t change your files. If anything needs to be erased, you will be prompted.</source>
        <translation>测试不会更改你的文件。如有内容需要擦除，会先询问你。</translation>
    </message>
    <message>
        <location filename="../qml/pages/DrivePage.qml" line="231"/>
        <source>How long will it take?</source>
        <translation>需要多长时间？</translation>
    </message>
    <message>
        <location filename="../qml/pages/DrivePage.qml" line="232"/>
        <source>A quick probe takes about 1–15 mins. A full test can take hours.</source>
        <translation>快速检测约需 1–15 分钟。完整测试可能需要数小时。</translation>
    </message>
    <message>
        <location filename="../qml/pages/DrivePage.qml" line="193"/>
        <source>Drive detection unavailable</source>
        <translation>无法检测驱动器</translation>
    </message>
    <message>
        <location filename="../qml/pages/DrivePage.qml" line="242"/>
        <source>Continue</source>
        <translation>继续</translation>
    </message>
</context>
<context>
    <name>F3Controller</name>
    <message>
        <location filename="../backend/f3controller.cpp" line="138"/>
        <source>Could not start %1</source>
        <translation>无法启动 %1</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="292"/>
        <source>%1 is not installed</source>
        <translation>%1 未安装</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="293"/>
        <source>Install the f3 package (for example: sudo apt install f3) and try again.</source>
        <translation>请安装 f3 软件包（例如：sudo apt install f3），然后重试。</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="302"/>
        <source>Administrator access unavailable</source>
        <translation>无法获取管理员权限</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="303"/>
        <source>pkexec was not found, so %1 cannot get access to the drive. Install polkit, or run this program as root.</source>
        <translation>未找到 pkexec，因此 %1 无法访问驱动器。请安装 polkit，或以 root 身份运行本程序。</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="419"/>
        <source>Not enough memory</source>
        <translation>内存不足</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="420"/>
        <source>f3probe ran out of memory. Try again with &quot;Use less memory&quot; enabled.</source>
        <translation>f3probe 内存不足。请启用“使用更少内存”后重试。</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="424"/>
        <source>This is a partition, not a disk</source>
        <translation>这是分区，不是磁盘</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="425"/>
        <source>Quick probe has to run on the whole drive (for example /dev/sdb, not /dev/sdb1).</source>
        <translation>快速检测必须在整个驱动器上运行（例如 /dev/sdb，而不是 /dev/sdb1）。</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="429"/>
        <source>Not a USB drive</source>
        <translation>不是 U 盘</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="430"/>
        <source>f3probe only supports USB drives. Use the full test for SD cards in built-in readers and other devices.</source>
        <translation>f3probe 仅支持 U 盘。对于内置读卡器中的 SD 卡和其他设备，请使用完整测试。</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="435"/>
        <source>Permission denied</source>
        <translation>权限被拒绝</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="436"/>
        <source>The drive could not be accessed. It may be write-protected or in use.</source>
        <translation>无法访问驱动器。它可能处于写保护状态或正在使用中。</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="440"/>
        <location filename="../backend/f3controller.cpp" line="600"/>
        <source>Drive not found</source>
        <translation>未找到驱动器</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="445"/>
        <source>Drive is read-only</source>
        <translation>驱动器为只读</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="446"/>
        <source>The drive is mounted read-only or its write-protect switch is on.</source>
        <translation>驱动器以只读方式挂载，或其写保护开关已打开。</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="483"/>
        <location filename="../backend/f3controller.cpp" line="494"/>
        <source>Could not mount the drive</source>
        <translation>无法挂载驱动器</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="484"/>
        <source>udisksctl failed to mount %1.</source>
        <translation>udisksctl 挂载 %1 失败。</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="495"/>
        <source>The drive was mounted but its location could not be determined.</source>
        <translation>驱动器已挂载，但无法确定其挂载位置。</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="506"/>
        <source>
Using test files already on the drive; skipping the write step.
</source>
        <translation>
使用驱动器上已有的测试文件；跳过写入步骤。
</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="524"/>
        <source>The drive is full</source>
        <translation>驱动器已满</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="525"/>
        <source>The full test needs free space to write its test files. Delete some files or reformat the drive, then try again.</source>
        <translation>完整测试需要可用空间来写入测试文件。请删除一些文件或重新格式化驱动器，然后重试。</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="531"/>
        <source>Writing test data failed</source>
        <translation>写入测试数据失败</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="532"/>
        <source>f3write stopped with exit code %1. See the log for details.</source>
        <translation>f3write 已停止，退出代码为 %1。详情请查看日志。</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="554"/>
        <source>Verifying test data failed</source>
        <translation>校验测试数据失败</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="555"/>
        <source>f3read stopped with exit code %1. See the log for details.</source>
        <translation>f3read 已停止，退出代码为 %1。详情请查看日志。</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="559"/>
        <source>No test data found</source>
        <translation>未找到测试数据</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="560"/>
        <source>There were no test files to verify. Turn off &quot;Use test files already on the drive&quot; and run the test again.</source>
        <translation>没有可校验的测试文件。请关闭“使用驱动器上已有的测试文件”，然后重新运行测试。</translation>
    </message>
    <message numerus="yes">
        <location filename="../backend/f3controller.cpp" line="361"/>
        <source>
Removed %n test file(s) from the drive.
</source>
        <translation>
            <numerusform>
已从驱动器中删除 %n 个测试文件。
</numerusform>
        </translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="346"/>
        <location filename="../backend/f3controller.cpp" line="570"/>
        <source>
Note: the drive could not be unmounted automatically.
</source>
        <translation>
注意：无法自动卸载驱动器。
</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="414"/>
        <source>Test cancelled</source>
        <translation>测试已取消</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="415"/>
        <source>The password prompt was closed. Nothing on the drive was changed.</source>
        <translation>密码提示已关闭。驱动器上的内容没有任何更改。</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="441"/>
        <source>The drive no longer exists. It may have been unplugged.</source>
        <translation>驱动器已不存在，可能已被拔出。</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="601"/>
        <source>%1 is no longer connected. Plug the drive in and choose it again.</source>
        <translation>%1 已断开连接。请插入驱动器，然后重新选择。</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="605"/>
        <source>The drive has changed</source>
        <translation>驱动器已更改</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="606"/>
        <source>%1 is now a different drive (%2). Nothing was done to it. Choose the drive again on the first page.</source>
        <translation>%1 现在是另一个驱动器（%2）。未对其进行任何操作。请在第一页重新选择驱动器。</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="655"/>
        <source>Could not unmount %1</source>
        <translation>无法卸载 %1</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="656"/>
        <source>Close any files or windows using the drive and try again.</source>
        <translation>请关闭正在使用该驱动器的文件或窗口，然后重试。</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="667"/>
        <source>The probe was interrupted</source>
        <translation>检测被中断</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="668"/>
        <source>f3probe stopped unexpectedly. Data on the drive may not have been restored.</source>
        <translation>f3probe 意外停止。驱动器上的数据可能未被恢复。</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="675"/>
        <source>The probe failed</source>
        <translation>检测失败</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="676"/>
        <source>f3probe stopped with exit code %1. See the log for details.</source>
        <translation>f3probe 已停止，退出代码为 %1。详情请查看日志。</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="97"/>
        <source>%1 bytes</source>
        <translation>%1 字节</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="707"/>
        <source>Fixing the drive failed</source>
        <translation>修复驱动器失败</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="708"/>
        <source>f3fix stopped with exit code %1. See the log for details.</source>
        <translation>f3fix 已停止，退出代码为 %1。详情请查看日志。</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="728"/>
        <source>Fake Flash Finder report — %1</source>
        <translation>Fake Flash Finder 报告 — %1</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="730"/>
        <source>Target: %1</source>
        <translation>目标：%1</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="731"/>
        <source>Test: %1</source>
        <translation>测试：%1</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="731"/>
        <source>Full test (f3write + f3read)</source>
        <translation>完整测试（f3write + f3read）</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="732"/>
        <source>Fix (f3fix)</source>
        <translation>修复（f3fix）</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="733"/>
        <source>Quick probe (f3probe)</source>
        <translation>快速检测（f3probe）</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="734"/>
        <source>Result: %1</source>
        <translation>结果：%1</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="748"/>
        <source>%1: %2 (%3 bytes)</source>
        <translation>%1：%2（%3 字节）</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="753"/>
        <source>Data OK</source>
        <translation>数据完好</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="754"/>
        <source>Data lost</source>
        <translation>数据丢失</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="755"/>
        <source>Write speed</source>
        <translation>写入速度</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="756"/>
        <source>Read speed</source>
        <translation>读取速度</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="758"/>
        <source>Fake type</source>
        <translation>假冒类型</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="759"/>
        <source>Announced size</source>
        <translation>标称容量</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="760"/>
        <source>Usable size</source>
        <translation>可用容量</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="761"/>
        <source>Block size</source>
        <translation>块大小</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="762"/>
        <source>Module</source>
        <translation>模块</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="763"/>
        <source>Probe time</source>
        <translation>检测用时</translation>
    </message>
    <message>
        <location filename="../backend/f3controller.cpp" line="766"/>
        <source>f3 version: %1</source>
        <translation>f3 版本：%1</translation>
    </message>
</context>
<context>
    <name>HelpDrawer</name>
    <message>
        <location filename="../qml/components/HelpDrawer.qml" line="57"/>
        <source>Help</source>
        <translation>帮助</translation>
    </message>
    <message>
        <location filename="../qml/components/HelpDrawer.qml" line="66"/>
        <source>Close help</source>
        <translation>关闭帮助</translation>
    </message>
    <message>
        <location filename="../qml/components/HelpDrawer.qml" line="86"/>
        <source>What this app does</source>
        <translation>本应用的用途</translation>
    </message>
    <message>
        <location filename="../qml/components/HelpDrawer.qml" line="87"/>
        <source>Counterfeit flash drives and memory cards report more capacity than they really have. Files written past the real capacity are silently lost. This app uses &lt;a href=&quot;https://github.com/AltraMayor/f3&quot;&gt;F3 (Fight Flash Fraud)&lt;/a&gt; to find out how much of a drive actually works.</source>
        <translation>假冒的 U 盘和存储卡（扩容盘）报告的容量比实际容量大。写入超出实际容量的文件会悄无声息地丢失。本应用使用 &lt;a href=&quot;https://github.com/AltraMayor/f3&quot;&gt;F3（Fight Flash Fraud）&lt;/a&gt; 来查明驱动器实际可用的容量。</translation>
    </message>
    <message>
        <location filename="../qml/components/HelpDrawer.qml" line="95"/>
        <source>Quick probe</source>
        <translation>快速检测</translation>
    </message>
    <message>
        <location filename="../qml/components/HelpDrawer.qml" line="96"/>
        <source>Uses &lt;b&gt;f3probe&lt;/b&gt; to write and read a sample of blocks directly on the device. It usually takes a few minutes, works on USB drives only, and needs your administrator password. Data on the drive is backed up in memory and restored afterwards, but a power loss or unplugging the drive during the probe can lose it. &lt;b&gt;Back up first.&lt;/b&gt;&lt;br&gt;&lt;br&gt;&lt;b&gt;Use less memory&lt;/b&gt; makes the probe slower but able to run on machines with little RAM. &lt;b&gt;Destructive mode&lt;/b&gt; skips restoring blocks: it is faster but erases data on the drive.</source>
        <translation>使用 &lt;b&gt;f3probe&lt;/b&gt; 直接在设备上写入并读取部分数据块。通常只需几分钟，仅适用于 U 盘，并且需要你的管理员密码。驱动器上的数据会先备份到内存中，结束后再恢复，但检测期间断电或拔出驱动器可能导致数据丢失。&lt;b&gt;请先备份。&lt;/b&gt;&lt;br&gt;&lt;br&gt;&lt;b&gt;使用更少内存&lt;/b&gt;会让检测变慢，但可以在内存较小的电脑上运行。&lt;b&gt;破坏模式&lt;/b&gt;不恢复数据块：速度更快，但会擦除驱动器上的数据。</translation>
    </message>
    <message>
        <location filename="../qml/components/HelpDrawer.qml" line="106"/>
        <source>Full test</source>
        <translation>完整测试</translation>
    </message>
    <message>
        <location filename="../qml/components/HelpDrawer.qml" line="107"/>
        <source>Uses &lt;b&gt;f3write&lt;/b&gt; to fill the drive&apos;s free space with test files, then &lt;b&gt;f3read&lt;/b&gt; to verify every byte. It is slow (often an hour or more for large drives) but checks all free space and measures real read and write speeds. Existing files are not touched. The drive is mounted automatically if needed, and test files are removed at the end unless you choose to keep them.</source>
        <translation>使用 &lt;b&gt;f3write&lt;/b&gt; 将测试文件写满驱动器的可用空间，然后用 &lt;b&gt;f3read&lt;/b&gt; 校验每一个字节。速度较慢（大容量驱动器通常需要一小时或更久），但会检查所有可用空间，并测量真实的读写速度。现有文件不会受到影响。如有需要，驱动器会被自动挂载；除非你选择保留，测试文件会在结束时删除。</translation>
    </message>
    <message>
        <location filename="../qml/components/HelpDrawer.qml" line="116"/>
        <source>Fixing a counterfeit drive</source>
        <translation>修复假冒驱动器</translation>
    </message>
    <message>
        <location filename="../qml/components/HelpDrawer.qml" line="117"/>
        <source>After a quick probe finds a counterfeit, &lt;b&gt;f3fix&lt;/b&gt; can rewrite the partition table so that only the real capacity is used. This erases the partition table. Afterwards, create a new filesystem on the drive with a disk manager.</source>
        <translation>快速检测发现假冒驱动器后，&lt;b&gt;f3fix&lt;/b&gt; 可以重写分区表，使驱动器只使用其真实容量。这会擦除分区表。之后，请用磁盘管理工具在驱动器上创建新的文件系统。</translation>
    </message>
    <message>
        <location filename="../qml/components/HelpDrawer.qml" line="124"/>
        <source>About</source>
        <translation>关于</translation>
    </message>
    <message>
        <location filename="../qml/components/HelpDrawer.qml" line="125"/>
        <source>Fake Flash Finder %1 · f3 %2&lt;br&gt;By Peter van der Woude · &lt;a href=&quot;mailto:pandawoude@gmail.com&quot;&gt;pandawoude@gmail.com&lt;/a&gt;&lt;br&gt;&lt;br&gt;Based on &lt;a href=&quot;https://github.com/zwpwjwtz/f3-qt&quot;&gt;F3 Qt&lt;/a&gt; by Tianze Wang. Tests are run by &lt;a href=&quot;https://github.com/AltraMayor/f3&quot;&gt;F3&lt;/a&gt; by Michel Machado.&lt;br&gt;&lt;br&gt;Licensed under the GNU GPL v3 or later. This program comes with ABSOLUTELY NO WARRANTY.</source>
        <translation>Fake Flash Finder %1 · f3 %2&lt;br&gt;作者：Peter van der Woude · &lt;a href=&quot;mailto:pandawoude@gmail.com&quot;&gt;pandawoude@gmail.com&lt;/a&gt;&lt;br&gt;&lt;br&gt;基于 Tianze Wang 的 &lt;a href=&quot;https://github.com/zwpwjwtz/f3-qt&quot;&gt;F3 Qt&lt;/a&gt;。测试由 Michel Machado 的 &lt;a href=&quot;https://github.com/AltraMayor/f3&quot;&gt;F3&lt;/a&gt; 执行。&lt;br&gt;&lt;br&gt;采用 GNU GPL v3 或更高版本授权。本程序不提供任何担保。</translation>
    </message>
    <message>
        <location filename="../qml/components/HelpDrawer.qml" line="134"/>
        <source>not found</source>
        <translation>未找到</translation>
    </message>
</context>
<context>
    <name>LogView</name>
    <message>
        <location filename="../qml/components/LogView.qml" line="13"/>
        <source>Hide technical details</source>
        <translation>隐藏技术细节</translation>
    </message>
    <message>
        <location filename="../qml/components/LogView.qml" line="16"/>
        <source>F3 counts 1 GB as 1,073,741,824 bytes, so its sizes look about 7% smaller than in the rest of the app.</source>
        <translation>F3 将 1 GB 计为 1,073,741,824 字节，因此它显示的容量比应用其他地方约小 7%。</translation>
    </message>
    <message>
        <location filename="../qml/components/LogView.qml" line="12"/>
        <source>Show technical details</source>
        <translation>显示技术细节</translation>
    </message>
</context>
<context>
    <name>Main</name>
    <message>
        <location filename="../qml/Main.qml" line="15"/>
        <location filename="../qml/Main.qml" line="137"/>
        <source>Fake Flash Finder</source>
        <translation>Fake Flash Finder</translation>
    </message>
    <message>
        <location filename="../qml/Main.qml" line="75"/>
        <source>Stop the test and quit?</source>
        <translation>停止测试并退出？</translation>
    </message>
    <message>
        <location filename="../qml/Main.qml" line="76"/>
        <source>The test is still running. Test files written so far will be removed.</source>
        <translation>测试仍在进行。已写入的测试文件将被删除。</translation>
    </message>
    <message>
        <location filename="../qml/Main.qml" line="77"/>
        <source>Stop and quit</source>
        <translation>停止并退出</translation>
    </message>
    <message>
        <location filename="../qml/Main.qml" line="91"/>
        <source>Please wait for this step to finish</source>
        <translation>请等待此步骤完成</translation>
    </message>
    <message>
        <location filename="../qml/Main.qml" line="92"/>
        <source>The drive is being accessed directly. Quitting now could leave data on it unrecovered. The app will be ready to close as soon as this step completes.</source>
        <translation>正在直接访问驱动器。现在退出可能导致其中的数据无法恢复。此步骤完成后即可关闭应用。</translation>
    </message>
    <message>
        <location filename="../qml/Main.qml" line="94"/>
        <source>OK</source>
        <translation>确定</translation>
    </message>
    <message>
        <location filename="../qml/Main.qml" line="143"/>
        <source>Flash drive authenticity tester</source>
        <translation>U 盘真伪检测工具</translation>
    </message>
    <message>
        <location filename="../qml/Main.qml" line="161"/>
        <source>Help</source>
        <translation>帮助</translation>
    </message>
    <message>
        <location filename="../qml/Main.qml" line="171"/>
        <source>F3 is not installed</source>
        <translation>未安装 F3</translation>
    </message>
    <message>
        <location filename="../qml/Main.qml" line="172"/>
        <source>Install the f3 package (for example: sudo apt install f3), then restart this app.</source>
        <translation>请安装 f3 软件包（例如：sudo apt install f3），然后重新启动本应用。</translation>
    </message>
</context>
<context>
    <name>OptionCard</name>
    <message>
        <location filename="../qml/components/OptionCard.qml" line="88"/>
        <source>Recommended</source>
        <translation>推荐</translation>
    </message>
</context>
<context>
    <name>ProgressPage</name>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="267"/>
        <source>elapsed</source>
        <translation>已用时</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="24"/>
        <source>Rewrite the partition table</source>
        <translation>重写分区表</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="26"/>
        <source>Get the drive ready</source>
        <translation>准备驱动器</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="27"/>
        <source>Check the real capacity</source>
        <translation>检查真实容量</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="28"/>
        <source>Open the drive</source>
        <translation>打开驱动器</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="29"/>
        <source>Write test files</source>
        <translation>写入测试文件</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="30"/>
        <source>Read them back and check every byte</source>
        <translation>读回并校验每一个字节</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="31"/>
        <source>Clean up</source>
        <translation>清理</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="43"/>
        <source>Keep the drive plugged in. This only takes a moment.</source>
        <translation>请保持驱动器连接。这只需要片刻。</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="164"/>
        <source>Done</source>
        <translation>完成</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="204"/>
        <source>Fixing %1</source>
        <translation>正在修复 %1</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="205"/>
        <source>Testing %1</source>
        <translation>正在测试 %1</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="216"/>
        <source>Full test</source>
        <translation>完整测试</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="216"/>
        <source>you can keep using your computer meanwhile</source>
        <translation>测试期间你可以继续使用电脑</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="219"/>
        <source>Quick probe</source>
        <translation>快速检测</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="219"/>
        <source>keep the drive plugged in</source>
        <translation>请保持驱动器连接</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="221"/>
        <source>Making the drive use only its real capacity</source>
        <translation>正在让驱动器只使用其真实容量</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="268"/>
        <source>%1 left</source>
        <translation>剩余 %1</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="304"/>
        <source>Read speed</source>
        <translation>读取速度</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="304"/>
        <source>Write speed</source>
        <translation>写入速度</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="311"/>
        <source>Elapsed</source>
        <translation>已用时间</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="317"/>
        <source>Started</source>
        <translation>开始时间</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="336"/>
        <source>Show what F3 is doing</source>
        <translation>显示 F3 正在做什么</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="337"/>
        <source>Hide what F3 is doing</source>
        <translation>隐藏 F3 正在做什么</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="355"/>
        <source>Safe to stop at any time. Your files are kept and test files are removed.</source>
        <translation>可以随时安全停止。你的文件会保留，测试文件会被删除。</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="356"/>
        <source>This step can&apos;t be interrupted safely.</source>
        <translation>此步骤无法安全中断。</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="366"/>
        <location filename="../qml/pages/ProgressPage.qml" line="376"/>
        <source>Stop test</source>
        <translation>停止测试</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="374"/>
        <source>Stop the test?</source>
        <translation>停止测试？</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="375"/>
        <source>Your files are kept and the test files written so far are removed. There won&apos;t be a result.</source>
        <translation>你的文件会保留，已写入的测试文件会被删除。不会得出结果。</translation>
    </message>
    <message>
        <location filename="../qml/pages/ProgressPage.qml" line="377"/>
        <source>Keep testing</source>
        <translation>继续测试</translation>
    </message>
</context>
<context>
    <name>QObject</name>
    <message>
        <location filename="../backend/drivemodel.cpp" line="297"/>
        <source>SD card</source>
        <translation>SD 卡</translation>
    </message>
    <message>
        <location filename="../backend/drivemodel.cpp" line="298"/>
        <source>USB drive</source>
        <translation>U 盘</translation>
    </message>
</context>
<context>
    <name>ResultPage</name>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="49"/>
        <source>Test stopped</source>
        <translation>测试已停止</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="50"/>
        <source>Drive fixed</source>
        <translation>驱动器已修复</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="51"/>
        <source>This drive is genuine</source>
        <translation>此驱动器是真的</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="52"/>
        <source>All tested data verified</source>
        <translation>所有测试数据均已校验</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="54"/>
        <source>Data was lost</source>
        <translation>数据已丢失</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="55"/>
        <source>This drive is damaged</source>
        <translation>此驱动器已损坏</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="56"/>
        <source>Test finished</source>
        <translation>测试完成</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="66"/>
        <source>All %1 of test data was written and read back intact.</source>
        <translation>全部 %1 测试数据均已写入并完整读回。</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="95"/>
        <source>Fix this drive?</source>
        <translation>修复此驱动器？</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="244"/>
        <source>%1 · %2 · finished in %3</source>
        <translation>%1 · %2 · 用时 %3</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="246"/>
        <source>Full test</source>
        <translation>完整测试</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="246"/>
        <source>Quick probe</source>
        <translation>快速检测</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="54"/>
        <source>This drive is fake</source>
        <translation>这是扩容假盘</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="60"/>
        <source>Your files are kept and the test files were removed. There is no result.</source>
        <translation>你的文件会保留，测试文件已删除。没有结果。</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="62"/>
        <source>It now shows its real size, %1. Format it with your disk manager before you use it.</source>
        <translation>它现在显示真实容量 %1。使用前请用磁盘管理工具将其格式化。</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="70"/>
        <source>All %1 of test data was written and read back intact. The other %2 of the drive wasn&apos;t tested, so it isn&apos;t confirmed genuine.</source>
        <translation>全部 %1 测试数据均已写入并完整读回。驱动器其余 %2 未经测试，因此不能确认是真的。</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="72"/>
        <source>All %1 of test data was written and read back intact. The rest of the drive wasn&apos;t tested.</source>
        <translation>全部 %1 测试数据均已写入并完整读回。驱动器其余部分未经测试。</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="74"/>
        <source>%1 of the %2 written didn&apos;t read back correctly. Don&apos;t trust it with important files.</source>
        <translation>已写入的 %2 中有 %1 未能正确读回。请勿用它存放重要文件。</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="78"/>
        <source>It really holds the %1 it claims.</source>
        <translation>它确实拥有所标称的 %1。</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="80"/>
        <source>It says it holds %1, but only %2 really stores data. Anything saved past that is silently lost.</source>
        <translation>它标称 %1，但实际只能存储 %2。超出部分保存的内容会悄无声息地丢失。</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="83"/>
        <source>The drive didn&apos;t respond reliably. It may be failing.</source>
        <translation>驱动器响应不可靠，可能即将损坏。</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="96"/>
        <source>The drive will be set to its real size, %1. &lt;b&gt;Everything on it will be erased.&lt;/b&gt;</source>
        <translation>驱动器将被设置为其真实容量 %1。&lt;b&gt;上面的所有内容都将被擦除。&lt;/b&gt;</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="99"/>
        <source>Erase and fix</source>
        <translation>擦除并修复</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="246"/>
        <source>Drive fix</source>
        <translation>修复驱动器</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="278"/>
        <source>Written</source>
        <translation>已写入</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="278"/>
        <source>It claims</source>
        <translation>标称容量</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="280"/>
        <source>Read back intact</source>
        <translation>完整读回</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="280"/>
        <source>It really has</source>
        <translation>实际容量</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="282"/>
        <source>%1 lost</source>
        <translation>丢失 %1</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="283"/>
        <source>%1 missing</source>
        <translation>缺少 %1</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="288"/>
        <source>Write speed %1  ·  Read speed %2</source>
        <translation>写入速度 %1  ·  读取速度 %2</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="301"/>
        <source>What you can do</source>
        <translation>你可以怎么做</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="315"/>
        <source>Ask for a refund</source>
        <translation>申请退款</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="316"/>
        <source>Copy the report and send it to the seller as proof.</source>
        <translation>复制报告并发送给卖家作为证据。</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="317"/>
        <location filename="../qml/pages/ResultPage.qml" line="352"/>
        <source>Copied</source>
        <translation>已复制</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="317"/>
        <location filename="../qml/pages/ResultPage.qml" line="352"/>
        <source>Copy report</source>
        <translation>复制报告</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="324"/>
        <source>Make it safe to use</source>
        <translation>让它可以安全使用</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="325"/>
        <source>Shrink it to its real %1 so it stops losing files. This erases the drive.</source>
        <translation>将它缩小到真实容量 %1，以免继续丢失文件。这会擦除驱动器。</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="327"/>
        <source>Fix drive…</source>
        <translation>修复驱动器…</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="359"/>
        <source>Try again</source>
        <translation>重试</translation>
    </message>
    <message>
        <location filename="../qml/pages/ResultPage.qml" line="363"/>
        <source>Test another drive</source>
        <translation>测试其他驱动器</translation>
    </message>
</context>
<context>
    <name>StepHeader</name>
    <message>
        <location filename="../qml/components/StepHeader.qml" line="11"/>
        <source>Drive</source>
        <translation>驱动器</translation>
    </message>
    <message>
        <location filename="../qml/components/StepHeader.qml" line="11"/>
        <source>Test</source>
        <translation>测试</translation>
    </message>
    <message>
        <location filename="../qml/components/StepHeader.qml" line="11"/>
        <source>Run</source>
        <translation>运行</translation>
    </message>
    <message>
        <location filename="../qml/components/StepHeader.qml" line="11"/>
        <source>Results</source>
        <translation>结果</translation>
    </message>
</context>
<context>
    <name>TestPage</name>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="35"/>
        <source>f3probe is not installed.</source>
        <translation>f3probe 未安装。</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="40"/>
        <source>f3write and f3read are not installed.</source>
        <translation>f3write 和 f3read 未安装。</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="41"/>
        <source>The drive is read-only.</source>
        <translation>驱动器为只读。</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="61"/>
        <source>Erase this drive?</source>
        <translation>擦除此驱动器？</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="62"/>
        <source>Destructive mode does not restore the blocks it writes. &lt;b&gt;All data on %1 will be permanently lost.&lt;/b&gt;</source>
        <translation>破坏模式不会恢复它写入的数据块。&lt;b&gt;%1 上的所有数据都将永久丢失。&lt;/b&gt;</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="65"/>
        <source>Erase and probe</source>
        <translation>擦除并检测</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="139"/>
        <source>Quick probe</source>
        <translation>快速检测</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="159"/>
        <source>Full test</source>
        <translation>完整测试</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="36"/>
        <source>The quick probe only works with USB drives.</source>
        <translation>快速检测仅适用于 U 盘。</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="43"/>
        <source>The drive has no filesystem to write test files to. Use the quick probe, or format it first.</source>
        <translation>驱动器没有可写入测试文件的文件系统。请使用快速检测，或先将其格式化。</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="105"/>
        <source>How thorough should the test be?</source>
        <translation>测试要做到多彻底？</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="120"/>
        <source>%1 · %2</source>
        <translation>%1 · %2</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="140"/>
        <source>About 1–15 mins</source>
        <translation>约 1–15 分钟</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="141"/>
        <source>Checks whether the drive really holds as much as it claims. The best first test.</source>
        <translation>检查驱动器是否真的有标称的容量。最适合先做的测试。</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="144"/>
        <source>Erases the drive (destructive mode)</source>
        <translation>会擦除驱动器（破坏模式）</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="145"/>
        <location filename="../qml/pages/TestPage.qml" line="163"/>
        <source>Files on the drive are kept</source>
        <translation>驱动器上的文件会保留</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="146"/>
        <source>Asks for your password</source>
        <translation>需要输入密码</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="160"/>
        <source>Can take hours</source>
        <translation>可能需要数小时</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="161"/>
        <source>Fills the free space and reads every byte back. Also measures real speed.</source>
        <translation>写满可用空间并读回每一个字节。同时测量真实速度。</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="164"/>
        <source>No password needed</source>
        <translation>无需密码</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="196"/>
        <location filename="../qml/pages/TestPage.qml" line="211"/>
        <source>More options</source>
        <translation>更多选项</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="217"/>
        <source>Less memory, destructive mode</source>
        <translation>更少内存、破坏模式</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="218"/>
        <source>Reuse test files, keep test files</source>
        <translation>复用测试文件、保留测试文件</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="239"/>
        <source>Use less memory</source>
        <translation>使用更少内存</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="240"/>
        <source>Slower, for computers with little free RAM.</source>
        <translation>速度较慢，适用于可用内存较少的电脑。</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="246"/>
        <source>Destructive mode</source>
        <translation>破坏模式</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="247"/>
        <source>Faster and uses less memory, but erases all data on the drive.</source>
        <translation>速度更快且占用内存更少，但会擦除驱动器上的所有数据。</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="253"/>
        <source>Use test files already on the drive</source>
        <translation>使用驱动器上已有的测试文件</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="254"/>
        <source>Skip writing and only check files left by an earlier full test.</source>
        <translation>跳过写入，只检查之前完整测试留下的文件。</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="261"/>
        <source>Leave the .h2w files in place so the drive can be checked again later.</source>
        <translation>保留 .h2w 文件，以便以后再次检查驱动器。</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="271"/>
        <source>Everything on this drive will be erased</source>
        <translation>此驱动器上的所有内容都将被擦除</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="272"/>
        <source>Keep the drive plugged in until it&apos;s done</source>
        <translation>在完成之前请保持驱动器连接</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="274"/>
        <source>Destructive mode doesn&apos;t put back what it overwrites. Copy anything important off first.</source>
        <translation>破坏模式不会还原被覆盖的内容。请先把重要文件复制出来。</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="276"/>
        <source>It&apos;s unmounted before the probe starts. A fake drive can already have damaged files on it, so copy anything important off first.</source>
        <translation>检测开始前会先卸载驱动器。假冒驱动器上的文件可能已经损坏，请先把重要文件复制出来。</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="278"/>
        <source>A fake drive can already have damaged files on it. Copy anything important off first.</source>
        <translation>假冒驱动器上的文件可能已经损坏。请先把重要文件复制出来。</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="296"/>
        <source>Start quick probe</source>
        <translation>开始快速检测</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="296"/>
        <source>Start full test</source>
        <translation>开始完整测试</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="260"/>
        <source>Keep test files on the drive</source>
        <translation>在驱动器上保留测试文件</translation>
    </message>
    <message>
        <location filename="../qml/pages/TestPage.qml" line="291"/>
        <source>Back</source>
        <translation>返回</translation>
    </message>
</context>
</TS>
