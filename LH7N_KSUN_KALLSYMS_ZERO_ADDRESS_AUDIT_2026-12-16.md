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

