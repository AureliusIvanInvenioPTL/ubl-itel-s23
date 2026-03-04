The goal of this project is to unlock the bootloader (UBL) on the Itel S23 using CVE-2022-38694.

## Device Info

- **Brand:** Itel
- **Model:** Itel S665L (S23)
- **Android Version:** 12 (SDK 31)
- **Build:** S665L-F065OPRSUVApAqAr-S-GL-20250207V533
- **SoC:** Unisoc T606 (UMS9230)
- **CPU Architecture:** ARMv8 (64-bit)
- **CPU Cores:** 8 total (2x Cortex-A75 + 6x Cortex-A55, big.LITTLE)
- **Storage:** UFS, A/B slot
- **Serial:** 0992019361001233

## Unlock Process

The unlock uses `spd_dump` (CVE-2022-38694 exploit) to bypass Unisoc BootROM signature verification.

### Working Directory

All commands run from: `tools/spreadtrum_flash_linux/`

### Key Addresses (UMS9230 / Itel)

- FDL1 address: `0x65000800`
- FDL2 address: `0x9efffe00`
- No-verify address (primary): `0x65015f08`
- No-verify address (alt, used in Step 1): `0x65015f48`
- SPL offset for gen_spl-unlock: `0xfd28`

### Setup Before Running

1. Copy FDL + exploit files to working dir:
   ```
   cp ums9230/itel/fdl1-dl.bin ums9230/itel/fdl2-dl.bin ums9230/itel/fdl2-cboot.bin .
   cp ums9230/custom_exec_no_verify_65015f08.bin ums9230/custom_exec_no_verify_65015f48.bin .
   ```

2. Ensure udev rules are installed at `/etc/udev/rules.d/51-android.rules` for USB vendor IDs `18d1` (Google/Android) and `1782` (Spreadtrum/Unisoc).

3. All `spd_dump` commands require `sudo`.

### Steps Summary

1. **Backup & erase splloader** (phone ON, connected via USB, uses `0x65015f48`)
2. **Generate spl-unlock.bin**: `./gen_spl-unlock splloader.bin 0xfd28`
3. **Flash modified uboot** (BROM mode, uses `0x65015f08`)
4. **Send unlock payload** — success indicator: `device removed, exiting...`
5. **Verify unlock** — read miscdata: non-zero data = unlocked
6. **Restore splloader & uboot** — phone boots again, select Factory Reset

### Important Files

- `splloader.bin` / `uboot.bin` — device backup, DO NOT delete
- `spl-unlock.bin` — generated unlock payload
- `unlock.sh` — automated script for the full process
- See `README.md` for full documentation and credits
