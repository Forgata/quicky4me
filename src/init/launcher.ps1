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

if ($updated -or (-not $isRunning)) {
    $exeFile = Get-ChildItem -Path $appDir -Filter $exeName -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($exeFile) {
        Write-Host "Starting $($exeFile.Name)..." -ForegroundColor Cyan
        Start-Process -FilePath $exeFile.FullName -WorkingDirectory $exeFile.DirectoryName

        # shortcut creation
        $targetPath = Join-Path $exeFile.DirectoryName $exeFile.Name
        $shortcutPath = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\quicky4me.lnk"

        $WScriptShell = New-Object -ComObject WScript.Shell
        $shortcut = $WScriptShell.CreateShortcut($shortcutPath)
        $shortcut.TargetPath = $targetPath
        $shortcut.Save()


    }
    else {
        Write-Error "Could not find $exeName in $appDir. Initial download may have failed."
        Pause
    }
}
