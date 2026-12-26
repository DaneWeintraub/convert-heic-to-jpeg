# HEIC to JPEG for Windows

Right-click iPhone photos in File Explorer to create JPEG copies. Conversion runs on your PC and works offline. Your originals stay where they are.

**[Download the Windows installer (64-bit)](https://github.com/DaneWeintraub/convert-heic-to-jpeg/releases/latest/download/HEIC-to-JPEG-Setup-1.1.1.exe)** · [Release notes and SHA-256 checksum](https://github.com/DaneWeintraub/convert-heic-to-jpeg/releases/latest)

## Install

1. On **Windows 10 or 11 (x64)**, download the setup EXE above.
2. Run the file and follow the setup wizard. You don't need administrator rights, Python, or extra codecs.
3. In File Explorer, select one or more `.heic` or `.heif` files and right-click **Convert to JPEG**. On Windows 11, choose **Show more options** first.

The installer is unsigned. Windows may show an unknown-publisher warning, and antivirus scanning can delay the first launch. You can compare the download with the checksum on the release page using PowerShell from your downloads folder.

```powershell
Get-FileHash .\HEIC-to-JPEG-Setup-1.1.1.exe -Algorithm SHA256
```

## Where are my JPEGs?

Look beside the original photos. For example, converting `Beach.heic` creates `Beach.jpg`. If that file already exists, the new copy is called `Beach (2).jpg`. Successful right-click conversions finish silently. A dialog shows any errors.

- **For large batches** or if the menu is missing, open **HEIC to JPEG** from Start and select the files there. The classic Explorer command supports up to 100 files. Select only HEIC and HEIF files.
- **For cloud folders**, download the originals first and make sure you can write to the folder. Your sync provider may upload new JPEGs automatically.
- **Before sharing photos**, check their metadata. The converter preserves available EXIF data, which can include GPS location and camera details. The app itself doesn't upload images or collect usage data.

JPEG output uses quality 95 and 4:4:4 chroma sampling. The app applies orientation to the pixels, keeps the embedded color profile when available, and uses a white background for transparency.

## Uninstall

Go to **Windows Settings → Apps**, find **HEIC to JPEG**, and select **Uninstall**. This removes the app, Start shortcut, and right-click commands. Your photos and JPEG copies stay in place. Installation is per user and leaves the default photo viewer unchanged.

## Feedback

[Report an issue or suggest a change](https://github.com/DaneWeintraub/convert-heic-to-jpeg/issues). Include your Windows version, how you ran the app, and what happened. Issues are public. Remove personal paths, photo details, and other private information before posting.

## Build from source

Use 64-bit Python 3.11 on Windows and [Inno Setup 6](https://jrsoftware.org/isdl.php). From the project folder, double-click **Build-Installer.bat** or run the following in PowerShell.

```powershell
.\Build-Installer.ps1
```

The build creates a local `.venv`, installs the dependencies in [requirements.txt](requirements.txt), and writes the installer and checksum to `dist`. The first build needs internet access. If the compiler isn't detected, supply `-CompilerPath` with the full path to `ISCC.exe`. For a portable development executable, run `.\Build.ps1`. The developer Explorer scripts share registry entries with setup, so use them only on accounts without an installed copy.

To run from source and check the GUI without building an installer:

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe tools\verify_gui.py
.\.venv\Scripts\python.exe heic_to_jpeg.py
```

After building, run `.\tools\test_installer.ps1` in a disposable Windows account without an existing installation. It installs the app, tests the Explorer command, and uninstalls it. The sample in `tools` is a generated 80 × 60 solid-color image.

## License

The project code is available under the [MIT License](LICENSE). Bundled components have their own [licenses and notices](THIRD-PARTY-NOTICES.txt).
