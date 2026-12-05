$owner = "Forgata"
$repo = "quicky4me"
$zipName = "latest.zip"
$exeName = "quicky.exe"
$procName = [System.IO.Path]::GetFileNameWithoutExtension($exeName)

$ProgressPreference = 'SilentlyContinue'
$baseDir = $PSScriptRoot
$appDir = Join-Path $baseDir "app"
$versionFile = Join-Path $baseDir "current_v.txt"
$zipPath = Join-Path $baseDir $zipName

# check folder
if (-not (Test-Path $baseDir)) { New-Item -ItemType Directory -Path $baseDir -Force | Out-Null }

$updated = $false

try {
    Write-Host "quicky4me checking for updates ..." -ForegroundColor Green
    $latestUrl = "https://api.github.com/repos/$owner/$repo/releases/latest"
    $release = Invoke-RestMethod -Uri $latestUrl
    $latestTag = $release.tag_name

    $currentTag = if (Test-Path $versionFile) {
        (Get-Content $versionFile -Raw).Trim()
    }
    else {
        ""
    }

    # update
    if (($latestTag -ne $currentTag) -or (-not (Test-Path $appDir))) {
        Write-Host "New version found ($latestTag). Downloading..." -ForegroundColor Yellow
        $downloadUrl = "https://github.com/$owner/$repo/releases/latest/download/$zipName"
        Invoke-WebRequest -Uri $downloadUrl -OutFile $zipPath

        Get-Process -Name $procName -ErrorAction SilentlyContinue | Stop-Process -Force
        Start-Sleep -Seconds 1

        #folder delete
        if (Test-Path $appDir) {
            Write-Host "Removing old version..." -ForegroundColor Yellow
            Remove-Item -Path $appDir -Recurse -Force
        }

        #extract new zip
        Write-Host "Extracting new ZIP ($latestTag) ..." -ForegroundColor Green
        Expand-Archive -Path $zipPath -DestinationPath $appDir -Force
        Remove-Item -Path $zipPath -Force

        #save new tag
        Set-Content -Path $versionFile -Value $latestTag
        Write-Host "Updated to $latestTag!" -ForegroundColor Green
        $updated = $true
    }

}
catch {
    # Write-Warning "Update check failed: $($_.Exception.Message)"
    # Write-Warning "Attempting to launch existing version..."
}

#running

# $exeFile = Get-ChildItem -Path $appDir -Filter $exeName -Recurse | Select-Object -First 1

$isRunning = Get-Process -Name $procName -ErrorAction SilentlyContinue
$exeFile = Get-ChildItem -Path $appDir -Filter $exeName -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1

if ($updated -or (-not $isRunning)) {
    if ($exeFile) {
        Write-Host "Starting $($exeFile.Name)..." -ForegroundColor Cyan
        Start-Process -FilePath $exeFile.FullName -WorkingDirectory $exeFile.DirectoryName
    }
    else {
        Write-Error "Could not find $exeName in $appDir. Initial download may have failed."
        Pause
    }
}

if ($exeFile) {
    # shortcut creation
    $targetPath = Join-Path $exeFile.DirectoryName $exeFile.Name
    if (-not ("Quicky4Me.KnownFolders" -as [type])) {
        Add-Type @'
using System;
using System.Runtime.InteropServices;

namespace Quicky4Me
{
    public static class KnownFolders
    {
        [DllImport("shell32.dll", CharSet = CharSet.Unicode)]
        public static extern int SHGetKnownFolderPath(
            [MarshalAs(UnmanagedType.LPStruct)] Guid rfid,
            uint dwFlags,
            IntPtr hToken,
            out IntPtr pszPath);

        [DllImport("ole32.dll")]
        public static extern void CoTaskMemFree(IntPtr pv);
    }
}
'@
    }

    $folderIdPrograms = [Guid]"A77F5D77-2E2B-44C3-A6A2-ABA601054A51"
    $programsPathPtr = [IntPtr]::Zero
    $knownFolderResult = [Quicky4Me.KnownFolders]::SHGetKnownFolderPath(
        $folderIdPrograms,
        0,
        [IntPtr]::Zero,
        [ref]$programsPathPtr
    )

    if ($knownFolderResult -ne 0) {
        throw "Could not resolve the FOLDERID_Programs location (HRESULT $knownFolderResult)."
    }

    try {
        $programsPath = [Runtime.InteropServices.Marshal]::PtrToStringUni($programsPathPtr)
    }
    finally {
        [Quicky4Me.KnownFolders]::CoTaskMemFree($programsPathPtr)
    }

    $shortcutPath = Join-Path $programsPath "quicky4me.lnk"

    $WScriptShell = New-Object -ComObject WScript.Shell
    $shortcut = $WScriptShell.CreateShortcut($shortcutPath)
    $shortcut.TargetPath = $targetPath
    $shortcut.Save()
}
