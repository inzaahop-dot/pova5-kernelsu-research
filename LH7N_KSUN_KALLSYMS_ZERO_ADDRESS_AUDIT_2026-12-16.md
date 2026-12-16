# LH7n / KernelSU Next — kallsyms zero-address loader audit (2026-12-16)

Status: static source audit only. No module was loaded, no sysctl/security setting was changed, and no boot image or partition was modified.

## Pinned upstream source

Repository: https://github.com/KernelSU-Next/KernelSU-Next
Commit: `27f6c02a92446178d48e685abb76899e4be0562d`

Files inspected:
- `userspace/ksuinit/src/init.rs`
- `userspace/ksuinit/src/lib.rs`

Pinned source links:
- https://github.com/KernelSU-Next/KernelSU-Next/blob/27f6c02a92446178d48e685abb76899e4be0562d/userspace/ksuinit/src/init.rs
- https://github.com/KernelSU-Next/KernelSU-Next/blob/27f6c02a92446178d48e685abb76899e4be0562d/userspace/ksuinit/src/lib.rs

## 1. Loader path

The init stage checks whether KernelSU is already present. If not, it reads `/kernelsu.ko` and calls `ksuinit::load_module()`.

In `lib.rs`, `load_module()` delegates to `load_module_with_resolver()` using `resolve_kallsyms`. The latter:
1. collects undefined ELF symbols from the module;
2. resolves names against `/proc/kallsyms`;
3. rewrites every resolved undefined symbol as `SHN_ABS` with the returned address;
4. invokes the `init_module` syscall.

Names that the resolver returns as `None` are left undefined for the kernel's normal exported-symbol resolution path.

## 2. kptr_restrict handling

`Kptr::new()` reads `/proc/sys/kernel/kptr_restrict`, then attempts to write the value `1`. Its `Drop` implementation attempts to restore the saved value.

Important distinction:
- If reading or writing this sysctl fails, `Kptr::new()` returns an error. The kallsyms iterator is not created successfully, and symbol resolution fails before `init_module`.
- The source does not establish whether the write will succeed on the user's particular V782 kernel/SELinux policy. That has not been tested and must not be inferred from root UID alone.

## 3. Zero-address handling — confirmed source-level concern

The kallsyms parser converts the first field to a `u64`. It does not reject address zero. If a matching symbol name is found, `resolve_kallsyms()` assigns:

```rust
addrs[i] = Some(*addr);
```

There is no `addr != 0` guard in this path.

Later, `load_module_with_resolver()` matches `Some(addr)` and calls `bind_symbol()`. That function unconditionally changes the ELF symbol section index to `SHN_ABS` and stores the supplied address as `st_value`. It also has no non-zero-address guard.

Therefore, if the loader successfully reads kallsyms lines whose symbol addresses are zero, a matching symbol can be treated as resolved and rewritten as an absolute symbol at address zero. This is a confirmed property of the inspected source code.

## 4. What this means for the LH7n evidence

The user's previous static inventory found all 243 KSUN undefined symbol names in the saved `/proc/kallsyms` text, but every reported address was zero (consistent with the observed `kptr_restrict=2` environment).

That result:
- does **not** prove that the kernel lacks those symbols;
- does **not** prove that the KSUN module is ABI-compatible;
- cannot provide usable symbol addresses;
- does reveal a potential failure mode for this exact resolver if it receives zero-address entries.

Two possible outcomes remain, neither tested on-device:
1. The loader's attempt to set `kptr_restrict=1` fails: symbol resolution returns an error and the module load is not attempted.
2. The write succeeds but kallsyms still supplies zero addresses for relevant entries: the resolver may bind those names to address zero, which is not a valid compatibility result and may cause module-load failure or worse.

This audit does not recommend changing `kptr_restrict`, SELinux, or any other kernel security control to test either case.

## 5. Vermagic retry is separate

The same source contains a retry path that reads kernel log messages after an `init_module` failure, extracts the kernel-required vermagic string, rewrites the module's `.modinfo`, and retries once.

This only addresses a vermagic mismatch reported by the kernel. It does not repair unresolved symbols, zero symbol addresses, incompatible data structures, missing exports, or CRC/ABI differences.

## 6. Verdict

| Question | Static result |
|---|---|
| Does KSUN LKM resolve undefined names using `/proc/kallsyms`? | Confirmed |
| Does it attempt to change `kptr_restrict` temporarily? | Confirmed |
| Does the resolver reject address zero? | No; no zero guard found |
| Can a matching zero-address symbol become `SHN_ABS` at address zero? | Yes, source path confirmed |
| Will the sysctl write succeed on stock LH7n V782? | Unknown; not tested |
| Does this prove KSUN LKM incompatible with LH7n? | No |
| Is the existing 243-name / all-zero dump sufficient to validate compatibility? | No |

**Conclusion:** the current generic KSUN LKM cannot be declared compatible with stock LH7n V782. The source audit identifies a concrete zero-address handling risk in its kallsyms resolver. The prior all-zero dump cannot be used as evidence of symbol availability or compatibility. Keep this as a static research finding; do not test it by altering kernel security settings or loading the module.



## 7. Release v3.4.2 comparison (2026-12-16)

The official v3.4.2 source tag resolves to commit `4c706b5938665866ebe16944a481a7b91e3396af` (release page identifies short commit `4c706b5`). The following files were fetched from that exact commit and compared with the 2026-12-15 CI source commit `27f6c02a92446178d48e685abb76899e4be0562d`:
- `userspace/ksuinit/src/lib.rs`
- `userspace/ksuinit/src/init.rs`
- `userspace/ksud/src/late_load.rs`

Pinned release source:
- https://github.com/KernelSU-Next/KernelSU-Next/blob/4c706b5938665866ebe16944a481a7b91e3396af/userspace/ksuinit/src/lib.rs
- https://github.com/KernelSU-Next/KernelSU-Next/blob/4c706b5938665866ebe16944a481a7b91e3396af/userspace/ksuinit/src/init.rs

Findings:
1. **kptr handling is the same:** both revisions read `/proc/sys/kernel/kptr_restrict`, attempt to write `1`, and attempt to restore the previous value in `Drop`.
2. **The zero-address issue exists in v3.4.2 too:** the release implementation iterates kallsyms entries and, on a name match, unconditionally sets `st_shndx = SHN_ABS` and `st_value = addr`. There is no `addr != 0` test.
3. **The newer CI code is a refactor, not a fix for this case:** it factors symbol collection and binding into `resolve_kallsyms()` and `bind_symbol()`. A matching zero address becomes `Some(0)` and is also bound as `SHN_ABS` with value 0.
4. **Missing-name behavior is broadly the same:** symbols not matched in kallsyms remain undefined and are left for the kernel's normal exported-symbol resolver; the loader logs them.
5. **Vermagic retry remains separate:** both revisions retain a retry path that reads the kernel log, rewrites `.modinfo` vermagic, and retries `init_module`. This does not address zero addresses or ABI/CRC mismatch.

### Updated conclusion

The zero-address handling concern is **not limited to the December 15 CI build**. It is also present in the official v3.4.2 source corresponding to the user's previously verified release asset. This is a static source-level finding, not proof that the phone's loader will encounter zero addresses: the code first attempts to change `kptr_restrict`, and whether that succeeds on stock LH7n V782 is unknown. The saved all-zero kallsyms output therefore remains inconclusive as a runtime prediction and cannot validate compatibility.

No module was loaded, no security setting was changed, and no boot image or partition was modified.


## 8. Alternative symbol-resolution paths and kernel fallback (2026-12-16)

The pinned v3.4.2 userspace/ksuinit/src/lib.rs was inspected end-to-end. For the LKM path, the source exposes one address-discovery mechanism: kernel_symbols_iter() reads /proc/kallsyms while a Kptr guard is alive. load_module() calls that iterator, binds matching undefined symbols, and then invokes init_module. No second resolver (such as a kallsyms_lookup_name call, kprobe-based lookup, symbol_get, or a separate symbol-address service) appears in this userspace loader implementation.

There is a limited fallback, but it is not an alternate address source:
- A symbol name that is not found in the parsed kallsyms stream remains SHN_UNDEF.
- The kernel's normal module loader may then resolve it through its exported-symbol tables, subject to the kernel's export and version checks.
- A name that is found in kallsyms is instead rewritten to SHN_ABS with that address, including the zero-address case described above. It is no longer an undefined import for the normal resolver.

### ABI / MODVERSIONS consequence

This distinction matters with the stock config's CONFIG_MODVERSIONS=y. The normal kernel module-symbol resolution path can check the module's imported-symbol version CRCs for unresolved imports. A symbol that the userspace loader has already rewritten as an absolute ELF symbol is not presented to that normal undefined-symbol resolution path in the same way. Therefore, the LKM's __versions contents and the exact stock kernel ABI still need independent validation; matching symbol names or finding names in kallsyms is not a CRC compatibility proof.

The official v3.4.2 asset previously inspected has a __versions section, but the inspected section was empty. The later CI artifact also had an empty __versions section. Neither artifact therefore supplies a useful per-import CRC table for comparison against the exact V782 build.

### Result

- Confirmed: the inspected v3.4.2 LKM loader has one kallsyms-based address source; no alternate resolver was found in that code path.
- Confirmed: unmatched names are left for normal kernel exported-symbol resolution.
- Confirmed: matched names are rebound as absolute addresses, not left for the normal export resolver.
- Not established: whether the V782 kernel will expose non-zero addresses to this loader; whether the resulting addresses and internal data layouts are ABI-compatible; whether all required normal-export fallback symbols and CRCs match.
- Practical research verdict: this route cannot be validated from the current all-zero kallsyms dump, the generic KMI tag, or the vendor-module CRC sample. The missing decisive artifact remains the exact stock V782 kernel's symbol/CRC build metadata (or an equivalent authoritative ABI dump).

This is static source analysis only. No sysctl/security setting was changed, no module was loaded, and no device image or partition was modified.
