# URL of the installer
$exeUrl = "https://mirror.freedif.org/videolan/vlc/3.0.21/win32/vlc-3.0.21-win32.exe"
 
# Local path to save the installer
$exeDestinationPath = "C:\Temp\Downloads\vlc-3.0.21-win32.exe"
 
# Download the installer
Invoke-WebRequest -Uri $exeUrl -OutFile $exeDestinationPath
 
# Run the installer with silent installation and default settings
Start-Process -FilePath $exeDestinationPath -ArgumentList "/S"