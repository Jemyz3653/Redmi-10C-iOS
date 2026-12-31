# Redmi 10C AArch32 EL1 probe

This standalone program checks whether the Redmi 10C bootloader hands over execution at EL2 and whether a small AArch32 payload actually executes at EL1. It uses the previously recorded `rain` boot splash region at `0x5c000000` with a 2,880-byte stride. It changes pixels in the RAM framebuffer and does not access storage. Its output depends on the bootloader leaving the splash display active.

## Build and try

Build on Linux or WSL with Python 3 and GNU binutils for AArch64.

```sh
python3 probe/build.py
```

Only test on the unlocked Redmi 10C variant matching this framebuffer profile. Confirm the local Fastboot target before starting the probe. The program waits after drawing. To return to the bootloader or Android, use the phone's hardware restart.

```sh
fastboot getvar product
fastboot boot build/rain-el1-probe.img
```

| Strip at the top of the display | Result |
| --- | --- |
| Green | AArch32 payload executed and verified Supervisor mode. |
| Blue | Firmware supplied an entry level other than EL2. |
| Red | The CPU feature register did not advertise AArch32 support at EL1. |
| Purple | The AArch32 payload address was above the 4 GiB execution range. |
| Amber | The AArch64 stub reached the transition. AArch32 execution is unconfirmed. |
| No strip | Inconclusive. The image may not have started or the splash may be inactive. |

On 2026-12-31, the unlocked Redmi reported product `rain` in bootloader Fastboot. Fastboot returned `OKAY` for both sending and booting the 8 KiB v0.1.0 image. After handoff, the device was absent from both Fastboot and ADB. This confirms acceptance of the image. Visual confirmation of the diagnostic result is pending.

- [Linux arm64 image entry format](https://docs.kernel.org/arch/arm64/booting.html)
- [Android boot image version 4](https://source.android.com/docs/core/architecture/bootloader/boot-image-header)
