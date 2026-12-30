#!/usr/bin/env python3
"""Check or explicitly install one signed HomeBoard Next APK over local ADB."""
import argparse
import re
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

PACKAGE = 'com.homeboard.homeboard_flutter'


def output(*args):
    return subprocess.check_output(args, text=True, stderr=subprocess.PIPE)


def metadata(badging):
    match = re.search(r"package: name='([^']+)' versionCode='(\d+)' versionName='([^']+)'", badging)
    if not match or match[1] != PACKAGE:
        raise ValueError('This APK is not the separate HomeBoard Next app.')
    return int(match[2]), match[3]


def certificates(text):
    digests = tuple(sorted(set(re.findall(r'Signer #\d+ certificate SHA-256 digest: ([a-fA-F0-9]{64})', text))))
    if not digests:
        raise ValueError('Could not verify the APK signing certificate.')
    return tuple(d.lower() for d in digests)


def validate_update(code, installed_code, candidate_certs, installed_certs):
    if candidate_certs != installed_certs:
        raise ValueError('Signing identity differs. Update stopped; keep the existing key. Never uninstall to bypass this check.')
    if code < installed_code:
        raise ValueError('Version downgrade stopped. Build a higher versionCode.')
    return code > installed_code


def build_tools(sdk):
    versions = [p for p in (sdk / 'build-tools').iterdir()
                if re.fullmatch(r'\d+\.\d+\.\d+', p.name)]
    if not versions:
        raise ValueError('Android SDK build-tools are required.')
    return max(versions, key=lambda p: tuple(map(int, p.name.split('.'))))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    source = parser.add_mutually_exclusive_group(required=True)
    source.add_argument('--apk', type=Path, help='Signed local ARM32 APK')
    source.add_argument('--repo', help='GitHub OWNER/REPO with a published signed release')
    parser.add_argument('--tag', help='Exact release tag, for example v0.1.4')
    parser.add_argument('--serial', required=True, help='Explicit connected ADB device')
    parser.add_argument('--sdk', type=Path, default=Path.home() / 'Library/Android/sdk')
    parser.add_argument('--install', action='store_true', help='Install after validation; default is check only')
    args = parser.parse_args()
    if not re.fullmatch(r'[A-Za-z0-9_.:]+(?:-[A-Za-z0-9_.:]+)*', args.serial):
        parser.error('Use an explicit ADB serial or LAN host:port.')
    if args.repo and (not re.fullmatch(r'[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+', args.repo)
                      or not args.tag or not re.fullmatch(r'v\d+\.\d+\.\d+', args.tag)):
        parser.error('--repo requires OWNER/REPO and an exact --tag vX.Y.Z.')
    if args.apk and args.tag:
        parser.error('--tag is only used with --repo.')
    tools = build_tools(args.sdk)
    adb = str(args.sdk / 'platform-tools/adb')
    device = [adb, '-s', args.serial]
    with tempfile.TemporaryDirectory(prefix='homeboard-update-') as temp:
        folder = Path(temp)
        if args.repo:
            github_repo = 'github.com/' + args.repo
            draft = output('gh', 'release', 'view', args.tag, '--repo', github_repo, '--json', 'isDraft', '--jq', '.isDraft').strip()
            if draft != 'false':
                raise ValueError('Choose a published release, not a draft.')
            asset = f'HomeBoard-Next-{args.tag[1:]}-armv7.apk'
            output('gh', 'release', 'download', args.tag, '--repo', github_repo,
                   '--pattern', asset, '--dir', str(folder))
            apk = folder / asset
        else:
            apk = args.apk.resolve(strict=True)
        code, name = metadata(output(str(tools / 'aapt'), 'dump', 'badging', str(apk)))
        if args.repo and name != args.tag[1:]:
            raise ValueError('Release tag and APK version do not match.')
        with zipfile.ZipFile(apk) as archive:
            libs = {n for n in archive.namelist() if n.startswith('lib/') and n.endswith('.so')}
            required = {'lib/armeabi-v7a/libapp.so', 'lib/armeabi-v7a/libflutter.so'}
            if not required <= libs or any(not n.startswith('lib/armeabi-v7a/') for n in libs):
                raise ValueError('Expected the physical-device ARM32 APK, not an emulator/universal build.')
        candidate_certs = certificates(output(str(tools / 'apksigner'), 'verify', '--print-certs', str(apk)))
        if output(*device, 'get-state').strip() != 'device':
            raise ValueError('The selected ADB device is not ready.')
        if 'armeabi-v7a' not in output(*device, 'shell', 'getprop', 'ro.product.cpu.abilist').strip().split(','):
            raise ValueError('Selected device does not support the delivered ARM32 ABI.')
        paths = output(*device, 'shell', 'pm', 'path', PACKAGE).splitlines()
        base = next((p.removeprefix('package:').strip() for p in paths if p.endswith('/base.apk')), None)
        if not base:
            raise ValueError('HomeBoard Next is not installed; this command only performs upgrades.')
        installed_apk = folder / 'installed.apk'
        output(*device, 'pull', base, str(installed_apk))
        installed_certs = certificates(output(str(tools / 'apksigner'), 'verify', '--print-certs', str(installed_apk)))
        installed_code, _ = metadata(output(str(tools / 'aapt'), 'dump', 'badging', str(installed_apk)))
        newer = validate_update(code, installed_code, candidate_certs, installed_certs)
        print(f'Checked HomeBoard Next {name} (code {code}); device currently code {installed_code}. Signing identity matches.')
        if not newer:
            print('Already at this version. No installation performed.')
        elif not args.install:
            print('Update available. Check only; add --install to apply this exact APK.')
        else:
            # Android also enforces matching identity; never uninstall, clear, downgrade or change HOME.
            print(output(*device, 'install', '-r', str(apk)).strip())
            output(*device, 'shell', 'am', 'start', '-W', '-n', f'{PACKAGE}/.MainActivity')
            print('Update installed and HomeBoard Next reopened. Existing app data retained.')


if __name__ == '__main__':
    try:
        main()
    except (ValueError, OSError, subprocess.CalledProcessError, zipfile.BadZipFile) as error:
        print(f'Update stopped: {error}', file=sys.stderr)
        sys.exit(1)
