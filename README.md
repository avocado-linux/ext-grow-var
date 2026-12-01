# ext-grow-var

Grow `/var` to fill the disk on first boot.

A provisioned image sizes the `/var` partition for its own contents. On a larger SD card or
eMMC, `systemd-growfs` only grows the filesystem to the partition, so the extra space stays
unused and `/var` starts nearly full. This extension ships a one-shot service,
`avocado-grow-var.service`, that grows the partition to the end of the disk and then grows the
btrfs filesystem to match. A marker at `/var/lib/avocado/.resized-var` makes later boots a no-op.

It handles GPT and MBR partition tables, and a LUKS-encrypted `/var` (the LUKS and btrfs resize
then finishes in the initramfs on the next boot). It refuses to touch anything that is not a
whole disk holding a partition table.

`avocado-ext-dev` shipped this service up to 0.2.0 together with development tools. This
extension carries only the service, so production runtimes can use it.

## Using this extension

`ext-grow-var` is an [Avocado](https://avocadolinux.org) extension - a reusable fragment of
build- and runtime-configuration that you compose into your own Avocado project. To use it,
declare it as a package-sourced extension in your `avocado.yaml` and add it to a runtime:

```yaml
extensions:
  avocado-ext-grow-var:
    source:
      type: package
      version: "*"        # or pin an exact version

runtimes:
  my-runtime:
    extensions:
      - avocado-ext-grow-var
```

Then install and build:

```sh
avocado install   # fetches + installs the SDK, extensions and runtime deps from your config
avocado build     # builds the SDK compile steps, extensions and runtime images
```

`avocado install` pulls the extension from your target's package feed and merges its
config into your project; `avocado build` then produces the runtime.
