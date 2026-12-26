"""Exercise the installed Explorer command concurrently, without UI automation."""
import subprocess
import sys
from pathlib import Path

from PIL import Image
exe = Path(sys.argv[1]) / 'HEIC to JPEG.exe'
folder = Path(sys.argv[2]) / 'Photos with spaces'
folder.mkdir()
sources = [folder / 'First photo.heic', folder / 'Second photo.heif', folder / 'Third photo.HEIC', folder / 'Third photo.heif']
sample = Path(__file__).with_name('sample.heic').read_bytes()
for source in sources:
    source.write_bytes(sample)
originals = [source.read_bytes() for source in sources]
processes = [subprocess.Popen([str(exe), '--explorer', str(source)]) for source in sources]
try:
    for process in processes:
        code = process.wait(timeout=240)
        assert code == 0, f'Explorer conversion failed: exit {code:#x}'
finally:
    for process in processes:
        if process.poll() is None:
            process.terminate()
            process.wait(timeout=30)
for source in sources:
    with Image.open(source.with_suffix('.jpg')) as result:
        assert result.size == (80, 60) and result.mode == 'RGB'
        assert result.getexif()[305] == 'Installer smoke test'
first_jpeg = sources[0].with_suffix('.jpg').read_bytes()
assert (folder / 'Third photo (2).jpg').exists(), 'Concurrent same-stem images collided'
subprocess.run([str(exe), '--explorer', str(sources[0])], check=True, timeout=240)
assert sources[0].with_name('First photo (2).jpg').exists()
assert sources[0].with_suffix('.jpg').read_bytes() == first_jpeg
assert [source.read_bytes() for source in sources] == originals
bad = folder / 'invalid.heic'
bad.write_bytes(b'not a HEIC image')
assert subprocess.run([str(exe), '--quiet', str(bad)], timeout=240).returncode == 1
assert not bad.with_suffix('.jpg').exists()
print('PASS: four simultaneous Explorer commands, same-stem collision, HEIC/HEIF, spaces, EXIF, repeat naming, originals, corrupt input.')
