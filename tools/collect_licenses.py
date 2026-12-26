"""Keep installed dependency license notices beside the distributed binaries."""
from importlib.metadata import distribution
from pathlib import Path
import shutil

root = Path(__file__).resolve().parents[1]
target = root / 'dist' / 'installer-app' / 'HEIC to JPEG' / 'licenses'
for name in ('Pillow', 'pi-heif', 'PySide6_Essentials', 'shiboken6'):
    package = distribution(name)
    for item in package.files or []:
        if 'license' in str(item).lower() and '.dist-info/' in str(item):
            dest = target / name / Path(str(item)).name
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(package.locate_file(item), dest)
python_license = Path(__import__('sys').base_prefix) / 'LICENSE.txt'
if python_license.exists():
    shutil.copyfile(python_license, target / 'Python-LICENSE.txt')
