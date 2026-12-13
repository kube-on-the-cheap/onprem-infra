# Talos - understairs cluster

## Nodes

| Node    | Role          | Hardware         | IP             |
| ------- | ------------- | ---------------- | -------------- |
| pi1     | control-plane | Raspberry Pi 4B  | 192.168.20.110 |
| minipc1 | worker        | Mini PC (x86_64) | 192.168.20.116 |

## Image Factory

Schematics are posted to the Image Factory API to obtain a content-addressable ID:

```bash
curl -X POST --data-binary @schematic.yaml https://factory.talos.dev/schematics
```

### Pi 4 schematic

ID: `3528f6192c4bd9dbf9f310f1141cbf2e7b6114ce6c04c67f2ba73e9eb7727dba`

```yaml
overlay:
    image: siderolabs/sbc-raspberrypi
    name: rpi_generic
    options:
        configTxt: |
            gpu_mem=32
            kernel=u-boot.bin
            arm_64bit=1
            arm_boost=1
            dtoverlay=disable-bt
            dtoverlay=disable-wifi
            dtoverlay=gpio-fan,gpiopin=14
# customization:
#     systemExtensions:
#         officialExtensions:
#             - siderolabs/btrfs
#             - siderolabs/fuse3
#             - siderolabs/glibc
#             - siderolabs/gvisor
#             - siderolabs/iscsi-tools
#             - siderolabs/lldpd
#             - siderolabs/util-linux-tools
```

### minipc1 schematic

ID: `95885fc6a7786b715813e6678d9f2e929e2831135588f09fa88867dc5815e692`, installer `factory.talos.dev/metal-installer/<ID>:<talos version>` (`machine.install.image` in `minipc1-worker.talos.sops.yaml`). Source: `minipc1-schematic.yaml`.

```yaml
customization:
  extraKernelArgs:
    - usb-storage.delay_use=0
```

minipc1 boots Talos from a USB SD card reader (`/dev/sda`). The kernel waits `usb-storage.delay_use` seconds (default 1) before scanning a new USB disk, and with that delay STATE showed up about 0.3 s after config acquisition, so the node booted into maintenance mode (3 of 3 reboots, 2026-12-12/13). The node boots a UKI, whose kernel command line is baked into the image, so the argument comes from this schematic rather than `machine.install.extraKernelArgs`. Apply a new schematic with `talosctl -n 192.168.20.116 upgrade --image <installer>`.
