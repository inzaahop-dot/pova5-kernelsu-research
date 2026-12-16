# LH7n stock kheaders: CONFIG_IKHEADERS confirmation (2026-12-16)

## New verified finding

The Dropbox file `/lh7n/stock_kernel_config.txt` was fetched and searched directly. It explicitly contains:

- line 137: `CONFIG_IKHEADERS=y`
- line 687: `CONFIG_KPROBES=y`
- line 788: `CONFIG_MODULES=y`
- line 792: `CONFIG_MODVERSIONS=y`
- line 738: `CONFIG_LTO_CLANG_FULL=y`
- lines 740-741: `CONFIG_CFI_CLANG=y`, `CONFIG_CFI_CLANG_SHADOW=y`
- `# CONFIG_MODULE_SIG is not set`

(Displayed line indices above are zero-based in the extracted text; the configuration values themselves are exact.)

This is stronger than a guess based on the archive name: the running stock kernel configuration enables in-kernel headers export. Therefore a `kheaders-5.10.209.tar.xz` archive is consistent with the stock kernel's `CONFIG_IKHEADERS` feature and is a relevant artifact for obtaining matching header files.

## Important limit

The archive bytes themselves could not be extracted in this analysis environment:
- Dropbox metadata confirms `/lh7n/kheaders-5.10.209.tar.xz`, size 3,606,600 bytes.
- Dropbox text extraction fails because the archive payload exceeds the connector's response limit.
- The one-time Dropbox download URL is not accessible to the runtime downloader/network from this environment.
- Dropbox search did not find separate files named `Module.symvers`, `System.map`, or `vmlinux`.

Thus archive contents have not been listed, and it is not verified whether it contains any symbol-version data. Standard in-kernel headers archives are useful for headers but should not be assumed to include `Module.symvers`; the latter is normally produced by a full kernel build.

## Consequence for KSUN LKM investigation

The exact stock config has the core KSU prerequisites and in-kernel headers support. This improves the prospects for reproducing a build environment, but it does not supply the missing proof of imported-symbol availability/exports/CRCs for the official KSUN v3.4.2 LKM.

To complete the archive inspection, the archive needs to be attached directly to the chat (or otherwise made available as a mounted binary file). No kernel/module was flashed or loaded.
