# ⓘ device_xiaomi_amethyst-kernel
Custom kernel tuned for this SM7635 device with `8/12/16GB` RAM:
- Xiaomi Redmi Note _14 Pro Plus_ 5G (`amethyst`)

If your device is not `amethyst` but has a compatible KMI,                
it is not recommended nor supported as the kernel is stripped down
to support this specific `SoC` and `OEM`.

## 📥 Download:
- 🔗 [Github Releases (Preferred)](https://github.com/chknkernel/device_xiaomi_amethyst-kernel/releases/latest)
- 🔗 [SourceForge mirror](https://sourceforge.net/projects/xiaomi-amethyst-chknkernel/files/)

![GitHub Release](https://img.shields.io/github/v/release/chknkernel/device_xiaomi_amethyst-kernel?include_prereleases&display_name=release&style=flat&logoColor=white&label=Latest%20version%3A&labelColor=black&color=black)

## 💡 What about KSU/KSU-N/SukiSU/..?
KernelSU developers state that the GKI mode is no longer maintained,
and the [release distribution of GKI images/zips has been stopped](https://kernelsu.org/guide/installation.html#introduction).

There's practically no reason for integrating these SU's anyway unless
you require something like manual hooks or non-LKM SuSFS.

## ⛔ Report Issues:
Please [report issues here](https://github.com/chknkernel/device_xiaomi_amethyst-kernel/issues), or to [my telegram](https://t.me/chkndrp)

I will be asking for the full log of the kernel `kmsg`:
```shell
adb shell "su -c dmesg" > kmsg.log
```

If flashing resulted in a soft-brick somewhy, you can flash your backup/ROM's boot image from the bootloader mode to get everything working again

## 🏗️ Build notes:
For building and doing automated builds using GitHub actions, [view this wiki](https://github.com/chknkernel/device_xiaomi_amethyst-kernel/wiki/Build-notes)

The actual source of this kernel is on the separate [`android14-6.1 branch`](https://github.com/chknkernel/device_xiaomi_amethyst-kernel/tree/android14-6.1).

## 🏗️ Kernel quirks:
For any other kernel developers out there. 

Here are some highlights of device-specific issues that i have found a fix to on this kernel,
i will be appending to this list every time i find something:

- Fixed display flicker after merging ~`6.1.142`:
  - [bc1213e37565774cdd9876587cab89f3b633ca3e](https://github.com/chknkernel/device_xiaomi_amethyst-kernel/commit/bc1213e37565774cdd9876587cab89f3b633ca3e)

## ©️ Credits:
I'd like to credit these people for some changes that have been applicable for this device,
and were cherry-picked:

- [kerneltoast](https://github.com/kerneltoast) - [Pzqqt](https://github.com/Pzqqt) - [WildKernels](https://github.com/WildKernels/kernel_patches)
- [ztc1997](https://github.com/ztc1997) - [arter97](https://github.com/arter97) - [kdrag0n](https://github.com/kdrag0n)

If you found some of [my own authored](https://stackoverflow.com/a/18754896) commits useful, i'd appreciate some credit as well.

Respect to the contributors behind the [Android Common Kernel](https://android.googlesource.com/kernel/common/) project, 
[LLVM](https://github.com/llvm), [ZSTD](https://github.com/meta/zstd), [Linux](https://github.com/torvalds/linux) itself and others. 
