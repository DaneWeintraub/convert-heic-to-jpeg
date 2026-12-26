from __future__ import annotations

import sys
import tempfile
from pathlib import Path

from PIL import Image, ImageOps
from pi_heif import register_heif_opener
from PySide6.QtCore import QObject, QThread, Signal, Slot
from PySide6.QtGui import QIcon
from PySide6.QtWidgets import (
    QApplication,
    QFileDialog,
    QMessageBox,
    QProgressDialog,
)


APP_NAME = "HEIC to JPEG"
SUPPORTED_SUFFIXES = {".heic", ".heif"}
JPEG_QUALITY = 95

register_heif_opener()


def resource_path(name: str) -> Path:
    base = Path(getattr(sys, "_MEIPASS", Path(__file__).resolve().parent))
    return base / name


def available_output_path(source: Path) -> Path:
    candidate = source.with_suffix(".jpg")
    index = 2
    while candidate.exists():
        candidate = source.with_name(f"{source.stem} ({index}).jpg")
        index += 1
    return candidate


def convert_image(source: Path) -> Path:
    if source.suffix.lower() not in SUPPORTED_SUFFIXES:
        raise ValueError("Only HEIC and HEIF images are supported.")
    if not source.is_file():
        raise FileNotFoundError(f"File not found: {source}")

    destination = available_output_path(source)
    # Explorer can start several processes, including photos with the same stem.
    # Give each conversion its own temporary file and publish without replacing
    # a JPEG another process created while this image was being decoded.
    with tempfile.NamedTemporaryFile(prefix=".heic-", suffix=".tmp", dir=source.parent, delete=False) as pending:
        temporary = Path(pending.name)

    try:
        with Image.open(source) as opened:
            exif = opened.getexif()
            icc_profile = opened.info.get("icc_profile")
            image = ImageOps.exif_transpose(opened)

            if image.mode in ("RGBA", "LA") or (
                image.mode == "P" and "transparency" in image.info
            ):
                rgba = image.convert("RGBA")
                flattened = Image.new("RGB", rgba.size, "white")
                flattened.paste(rgba, mask=rgba.getchannel("A"))
                image = flattened
            elif image.mode != "RGB":
                image = image.convert("RGB")

            save_options: dict[str, object] = {
                "format": "JPEG",
                "quality": JPEG_QUALITY,
                "subsampling": 0,
                "optimize": True,
            }
            if exif:
                # Pixels have already been rotated, so the saved orientation is normal.
                exif[274] = 1
                save_options["exif"] = exif.tobytes()
            if icc_profile:
                save_options["icc_profile"] = icc_profile

            image.save(temporary, **save_options)
        while True:
            try:
                # On Windows rename fails if the destination already exists.
                temporary.rename(destination)
                break
            except FileExistsError:
                destination = available_output_path(source)
        return destination
    except Exception:
        temporary.unlink(missing_ok=True)
        raise


class ConversionWorker(QObject):
    progress = Signal(int, str)
    finished = Signal(list, list)

    def __init__(self, sources: list[Path]) -> None:
        super().__init__()
        self.sources = sources

    def run(self) -> None:
        converted: list[Path] = []
        failures: list[tuple[Path, str]] = []
        for index, source in enumerate(self.sources, start=1):
            self.progress.emit(index - 1, source.name)
            try:
                converted.append(convert_image(source))
            except Exception as error:
                failures.append((source, str(error)))
        self.finished.emit(converted, failures)


def choose_sources() -> list[Path]:
    paths, _ = QFileDialog.getOpenFileNames(
        None,
        "Choose iPhone photos",
        "",
        "HEIC images (*.heic *.HEIC *.heif *.HEIF)",
    )
    return [Path(path) for path in paths]


def show_result(converted: list[Path], failures: list[tuple[Path, str]]) -> None:
    if converted and not failures:
        noun = "photo" if len(converted) == 1 else "photos"
        message = f"Converted {len(converted)} {noun} to JPEG."
        if len(converted) == 1:
            message += f"\n\nSaved as:\n{converted[0]}"
        QMessageBox.information(None, APP_NAME, message)
        return

    details = "\n".join(f"{path.name}: {error}" for path, error in failures)
    if converted:
        QMessageBox.warning(
            None,
            APP_NAME,
            f"Converted {len(converted)} image(s), but {len(failures)} failed.\n\n{details}",
        )
    else:
        QMessageBox.critical(None, APP_NAME, f"No images were converted.\n\n{details}")


def main() -> int:
    if "--quiet" in sys.argv:
        sources = [
            Path(value)
            for value in sys.argv[1:]
            if value != "--quiet" and Path(value).suffix.lower() in SUPPORTED_SUFFIXES
        ]
        if not sources:
            return 2
        succeeded = True
        for source in sources:
            try:
                convert_image(source)
            except Exception:
                succeeded = False
        return 0 if succeeded else 1

    if "--explorer" in sys.argv:
        sources = [Path(value) for value in sys.argv[1:] if Path(value).suffix.lower() in SUPPORTED_SUFFIXES]
        if not sources:
            return 2
        converted: list[Path] = []
        failures: list[tuple[Path, str]] = []
        for source in sources:
            try:
                converted.append(convert_image(source))
            except Exception as error:
                failures.append((source, str(error)))
        if failures:
            app = QApplication(sys.argv)
            app.setApplicationName(APP_NAME)
            app.setWindowIcon(QIcon(str(resource_path("app-icon.svg"))))
            show_result(converted, failures)
            return 1
        return 0

    app = QApplication(sys.argv)
    app.setApplicationName(APP_NAME)
    icon_path = resource_path("app-icon.svg")
    if icon_path.exists():
        app.setWindowIcon(QIcon(str(icon_path)))
    app.setStyle("Fusion")
    app.setStyleSheet(
        """
        QMessageBox, QFileDialog, QProgressDialog { background: #0b1424; color: #e8f0ff; }
        QLabel { color: #e8f0ff; font-size: 13px; }
        QPushButton { background: #18314f; color: #e8f0ff; border: 1px solid #315a86;
                      border-radius: 6px; padding: 7px 16px; }
        QPushButton:hover { background: #205c96; border-color: #4ba3ff; }
        QPushButton:focus { border: 2px solid #4ba3ff; }
        QProgressBar { border: 1px solid #315a86; border-radius: 5px; text-align: center;
                       background: #101f33; color: #e8f0ff; }
        QProgressBar::chunk { background: #2688d9; border-radius: 4px; }
        """
    )

    sources = [Path(value) for value in sys.argv[1:] if Path(value).suffix.lower() in SUPPORTED_SUFFIXES]
    if not sources:
        sources = choose_sources()
    if not sources:
        return 0

    dialog = QProgressDialog("Preparing conversion…", "", 0, len(sources))
    dialog.setWindowTitle(APP_NAME)
    dialog.setWindowIcon(app.windowIcon())
    dialog.setCancelButton(None)
    dialog.setMinimumDuration(300)
    dialog.setAutoClose(False)
    dialog.setValue(0)

    thread = QThread()
    worker = ConversionWorker(sources)
    worker.moveToThread(thread)
    thread.started.connect(worker.run)

    # QObject slots give queued signals a main-thread receiver. Plain Python
    # callbacks can run on the worker thread and must not update Qt widgets.
    class ConversionUI(QObject):
        @Slot(int, str)
        def progress(self, value: int, name: str) -> None:
            dialog.setValue(value)
            dialog.setLabelText(f"Converting {name}…")

        @Slot(list, list)
        def finish(self, converted: list, failures: list) -> None:
            dialog.setValue(len(sources))
            dialog.close()
            show_result(converted, failures)
            thread.quit()

    ui = ConversionUI()
    app.setQuitOnLastWindowClosed(False)
    worker.progress.connect(ui.progress)
    worker.finished.connect(ui.finish)
    thread.finished.connect(app.quit)
    thread.start()
    dialog.show()
    app.exec()
    thread.wait()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
