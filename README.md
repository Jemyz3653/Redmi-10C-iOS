# iOS experiments on Redmi 10C

[По-русски](README.ru.md)

This project documents experiments on a Redmi 10C reporting `rain`, with a Snapdragon 680 (SM6225) and a 720 × 1650 display.

## iOS 16.7.16

The device owner, [Jemyz3653](https://github.com/Jemyz3653), reported reaching the lock screen and using SpringBoard and its touchscreen. Early builds had display corruption and unreliable touch. The owner later reported that Safari could open a page but could freeze, and that sound, the microphone and Wi-Fi still needed work. These are reports from the device owner, and have not been independently reproduced for this publication.

The underlying port builds on work by the HackiOS team, dipa-studio (`ios-sweet`), MakrSas (`ios-topaz`) and taynotfound (`ios-rain`). Jemyz3653 tested the port and worked on builds for his FT8006S variant. This repository publishes the project status and the source of the independent CPU diagnostic described below.

## iOS 6.1

iOS 6.1 has no verified boot on this device. On 2026-12-31, [probe v0.2.0](https://github.com/Jemyz3653/Redmi-10C-iOS/releases/tag/probe-v0.2.0) displayed blue above cyan. The bootloader entered the probe in AArch64 at EL1, and the CPU feature register reported support for AArch32 at EL1. Changing EL1's execution state requires control at a higher exception level, which this Fastboot handoff does not provide. See the [device log](probe/README.md#device-log) for the observation and its limits.
