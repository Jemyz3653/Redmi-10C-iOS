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

## Display in v0.2.0

| Strip | Color | Result |
| --- | --- | --- |
| Top | Blue | AArch64 entry at EL1. |
| Top | White | AArch64 entry at EL2. |
| Top | Purple | Entry at another exception level. |
| Bottom | Cyan | The CPU advertises support for AArch32 at EL1. Entry at EL1 only allowed reading that feature. |
| Bottom | Green | The AArch32 payload actually executed in Supervisor mode. |
| Bottom | Red | The CPU advertises AArch64 only at EL1. |
| Bottom | Amber | The feature read or the EL2-to-EL1 test did not complete. |
| Bottom | Purple | An unknown feature value or a payload address above 4 GiB. |

## Device log

On 2026-12-31, bootloader Fastboot accepted and started the 8 KiB v0.2.0 image using a temporary boot. The device owner saw blue at the top and cyan underneath. The probe entered in AArch64 at EL1. Bits [7:4] of `ID_AA64PFR0_EL1` read as `0b0010`, indicating support for both AArch64 and AArch32 at EL1. This was a feature read. Execution of an AArch32 payload at EL1 on the handset remains unverified. In Armv8-A, changing the execution state of EL1 is controlled from a higher exception level.

On 2026-12-31, the unlocked Redmi reported product `rain` in bootloader Fastboot. Fastboot returned `OKAY` for sending and booting the 8 KiB v0.1.0 image. The device owner saw a blue strip, which confirms the v0.1.0 probe entered outside EL2. The first build drew a single strip.

| Strip in v0.1.0 | Result |
| --- | --- |
| Green | AArch32 payload executed and verified Supervisor mode. |
| Blue | Firmware supplied an entry level other than EL2. |
| Red | The CPU feature register did not advertise AArch32 support at EL1. |
| Purple | The AArch32 payload address was above the 4 GiB execution range. |
| Amber | The AArch64 stub reached the transition. AArch32 execution is unconfirmed. |
| No strip | Inconclusive. The image may not have started or the splash may be inactive. |

- [Linux arm64 image entry format](https://docs.kernel.org/arch/arm64/booting.html)
- [Android boot image version 4](https://source.android.com/docs/core/architecture/bootloader/boot-image-header)
- [Arm feature register ID_AA64PFR0_EL1](https://support.arm.com/documentation/ddi0601/2026-03/AArch64-Registers/ID-AA64PFR0-EL1--AArch64-Processor-Feature-Register-0)
- [Arm exception model and execution states](https://developer.arm.com/-/media/Arm%20Developer%20Community/PDF/Learn%20the%20Architecture/Exception%20model.pdf)
