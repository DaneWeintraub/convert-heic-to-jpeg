"""Check that conversion results are delivered on Qt's main thread."""
import os
import sys
from pathlib import Path

os.environ['QT_QPA_PLATFORM'] = 'offscreen'
root = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(root))
import heic_to_jpeg as converter
from PySide6.QtCore import QThread
from PySide6.QtWidgets import QApplication

folder = root / '.smoke-test' / 'gui-thread'
folder.mkdir(parents=True, exist_ok=True)
source = folder / 'photo.heic'
source.write_bytes((root / 'tools' / 'sample.heic').read_bytes())
results = []

def capture(converted, failures):
    results.append((QThread.currentThread() == QApplication.instance().thread(), converted, failures))

converter.show_result = capture
sys.argv = ['heic_to_jpeg.py', str(source)]
assert converter.main() == 0
assert len(results) == 1
on_main_thread, converted, failures = results[0]
assert on_main_thread and len(converted) == 1 and not failures, results
print('PASS: native GUI completes conversion; result callback runs on the Qt main thread.')
