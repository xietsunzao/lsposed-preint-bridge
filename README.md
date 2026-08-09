# LSPosed Preint Bridge

[![Magisk](https://img.shields.io/badge/Magisk-26.1%2B-blue.svg)](https://github.com/topjohnwu/Magisk)
[![Android](https://img.shields.io/badge/Android-12%2B-green.svg)](https://android.com)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

**Bridges LSPosed to Magisk preint for permanent compatibility on devices with timing issues**

## Problem It Solves

On some devices (particularly with specific Android 12/MIUI configurations), Magisk 26.1 attempts to initialize preint before the `/metadata` partition becomes available during first-stage mount. This causes:

- LSPosed SELinux policies never get staged
- LSPosed dex2oat wrapper fails with `fexecve failed with 13: Permission denied`
- Xposed modules don't function properly

## Solution

**LSPosed Preint Bridge** automatically bridges the gap by:

1. **Mounting preint** after `/metadata` becomes available
2. **Staging LSPosed policies** to the mounted preint directory
3. **Applying critical SELinux permissions** (both `execute_no_trans` AND `nosuid_transition`)
4. **Running automatically on every boot** - no manual intervention needed

## Device Compatibility

**Tested on:**
- Device: Ruby (MTK MT6877)
- Android: 12 / MIUI V14.0.3.0.SMOIDXM
- Magisk: 26.1:MAGISK:R (26100)
- LSPosed: v1.9.3_mod (7244)

**May work on:**
- Other devices with similar preint timing issues
- Android 12+ devices with Magisk 26.x
- Devices where LSPosed fails with fexecve errors

## Installation

### Via Magisk Manager (Recommended)

1. Download the latest module zip from [Releases](https://github.com/xietsunzao/lsposed-preint-bridge/releases)
2. Open Magisk Manager
3. Go to "Modules" section
4. Click "+" button and select the downloaded zip
5. Reboot your device

### Manual Installation

```bash
# Flash the module via recovery or use adb
adb reboot recovery
```

## How It Works

The module includes a `service.sh` script that runs at boot:

1. **Waits for system boot** (30 second delay)
2. **Creates preint directory** structure
3. **Mounts metadata partition** to preint location
4. **Copies LSPosed sepolicy.rule** to preint
5. **Applies both critical SELinux permissions**
6. **Verifies successful setup**

## Verification

After installation, verify it's working:

```bash
# Check preint mount
adb shell "su -c 'mount | grep preinit'"

# Check LSPosed policy is staged
adb shell "su -c 'ls -la /dev/*/.*magisk/preint/zygisk_lsposed/sepolicy.rule'"

# Test LSPosed functionality
# Install any app and check for dex2oat errors in logcat
adb install -r your-app.apk
adb logcat | grep -i dex2oat
```

## Troubleshooting

### Module not working after reboot?

1. **Check module status:**
   ```bash
   adb shell "su -c 'magisk --list-modules' | grep lsposed"
   ```

2. **Check service logs:**
   ```bash
   adb logcat | grep LSPosedPreintBridge
   ```

3. **Manual verification:**
   ```bash
   adb shell "su -c 'mount | grep preinit'"
   ```

### LSPosed still fails?

1. Ensure LSPosed module is installed
2. Check that `/data/adb/modules/zygisk_lsposed/sepolicy.rule` exists
3. Verify SELinux is still Enforcing (not Permissive)
4. Check for conflicting Magisk modules

## Technical Details

### Critical SELinux Permissions

The module applies **BOTH** required permissions (many guides miss the second one):

```bash
# File execution permission
allow dex2oat dex2oat_exec file execute_no_trans

# Process transition permission (critical!)
allow installd dex2oat process2 nosuid_transition
```

### Preint Device Configuration

The module uses device-specific configuration:
- **Preint device:** `/dev/block/sdc13` (metadata partition)
- **Mount point:** `/dev/fzrpakgdezuqkjw/.magisk/preint`

*Note: These paths are device-specific and may need adjustment for other devices.*

## Important Notes

- **Temporary fix until root cause is resolved** in Magisk updates
- **Requires root access** via Magisk
- **SELinux stays Enforcing** (security maintained)
- **Reversible** - simply remove the module and reboot
- **Device-specific** - may need configuration adjustments for other devices

## Development

### Building from Source

```bash
# Clone the repository
git clone https://github.com/xietsunzao/lsposed-preint-bridge.git
cd lsposed-preint-bridge

# Create module zip
zip -r LSPosedPreintBridge-v1.0.zip module.prop service.sh README.md LICENSE

# Flash via Magisk
```

### Contributing

Issues and pull requests are welcome! Especially:

- Device compatibility reports
- Configuration adjustments for other devices
- Bug fixes and improvements
- Documentation updates

## Acknowledgments

- **Magisk** by [topjohnwu](https://github.com/topjohnwu)
- **LSPosed** by [LSPosed Developers](https://github.com/LSPosed)
- Android community for debugging and testing

## License

```
MIT License

Copyright (c) 2026 xietsunzao

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## Support

- **Issues:** [GitHub Issues](https://github.com/xietsunzao/lsposed-preint-bridge/issues)
- **Discussions:** [GitHub Discussions](https://github.com/xietsunzao/lsposed-preint-bridge/discussions)

---

**Note:** This module is a workaround for Magisk 26.1 timing issues. Consider updating to newer Magisk versions when available for a permanent solution.
