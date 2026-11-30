"""Tests for tools/version.py, on a copy of the files it changes (run: python tools/test_version.py)."""
import os
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
fails = 0


def check(ok, what):
    global fails
    if not ok:
        fails += 1
        print('FAIL ', what)


def run(root, *args):
    p = subprocess.run([sys.executable, os.path.join(HERE, 'version.py')] + list(args), capture_output=True, text=True,
                       env=dict(os.environ, XIKEYS_ROOT=root))
    return p.returncode, (p.stdout + p.stderr).strip()


def setup(version, changelog, nl='\r\n'):
    root = tempfile.mkdtemp()
    for rel, key in (('addon/xikeys/xikeys.lua', 'addon.version'), ('windower/xikeys/xikeys.lua', '_addon.version')):
        os.makedirs(os.path.join(root, os.path.dirname(rel)))
        with open(os.path.join(root, rel), 'w', newline='') as f:
            f.write(nl.join(['-- x', "%s  = '%s';" % (key, version), "%s.name = 'xikeys';" % key.split('.')[0], '']))
    with open(os.path.join(root, 'CHANGELOG.md'), 'w', newline='') as f:
        f.write(changelog.replace('\n', nl))
    return root


def read(root, rel):
    with open(os.path.join(root, rel), newline='') as f:
        return f.read()


OLD = '# Changelog\n\n## 1.1.0 (2026-11-29)\n\n- old\n'
WITH = '# Changelog\n\n## Unreleased\n\n- new\n\n## 1.1.0 (2026-11-29)\n\n- old\n'

r = setup('1.1.0', OLD)
check(run(r, 'current') == (0, '1.1.0'), 'current')
check(run(r, 'packable')[0] == 0, 'a release with nothing unreleased packs')
check(run(r, 'next') == (0, '1.1.0.1'), 'next: a build number')
cl = read(r, 'CHANGELOG.md')
check(cl.startswith('# Changelog\r\n\r\n## Unreleased\r\n\r\n## 1.1.0'), 'next: an empty Unreleased made: %r' % cl[:50])
check("_addon.version  = '1.1.0.1';\r\n" in read(r, 'windower/xikeys/xikeys.lua'), 'next: Windower too, line ends kept')
check(run(r, 'next') == (0, '1.1.0.2'), 'next again: raised')
check(read(r, 'CHANGELOG.md').count('## Unreleased') == 1, '... one Unreleased only')
c, out = run(r, 'packable'); check(c == 1 and 'build' in out, 'a build does not pack: ' + out)
c, out = run(r, 'release'); check(c != 0 and 'empty' in out, 'an empty Unreleased does not release: ' + out)
shutil.rmtree(r)

r = setup('1.1.0.3', WITH, nl='\n')
c, out = run(r, 'release', '--version', '1.1.0'); check(c != 0, 'not after the last release: ' + out)
check(run(r, 'release', '--minor') == (0, '1.2.0'), 'release --minor')
cl = read(r, 'CHANGELOG.md')
check('## Unreleased' not in cl and '## 1.2.0 (' in cl and '- new\n\n## 1.1.0' in cl, 'the section renamed: %r' % cl)
check(run(r, 'current') == (0, '1.2.0'), 'set in both entries')
check(run(r, 'packable')[0] == 0, 'the release packs')
c, out = run(r, 'release', '--version', '1.2.0'); check(c != 0, 'released twice: refused')
shutil.rmtree(r)

r = setup('1.1.0.1', WITH)
check(run(r, 'release') == (0, '1.1.1'), 'release: the next patch by default')
check(run(r, 'release', '--major')[0] != 0, '... nothing left to release after it')
shutil.rmtree(r)

r = setup('1.2.0', WITH)
c, out = run(r, 'packable'); check(c == 1 and 'Unreleased' in out, 'lines under Unreleased do not pack: ' + out)
with open(os.path.join(r, 'windower/xikeys/xikeys.lua'), 'w') as f:
    f.write("_addon.version = '1.1.9';\n")
c, out = run(r, 'current'); check(c != 0 and 'differ' in out, 'the two entries differ: ' + out)
shutil.rmtree(r)

check(run(ROOT, 'current')[0] == 0, "the repository's own version reads")

print('test_version.py: %s' % ('all pass' if fails == 0 else '%d failed' % fails))
sys.exit(1 if fails else 0)
