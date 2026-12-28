# Installs Shushit 1.1.1 for you only, without an administrator:
#   irm https://shashgreninja.github.io/shushit-site/install.ps1 | iex
# It downloads the same installer as the website, stops if that isn't exactly the file we published,
# runs it without a window and opens Shushit. To remove it, use Windows Settings > Apps > Installed apps.
& {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'
    $address = 'https://github.com/ShashGreninja/shushit-site/releases/download/v1.1.1-beta.2/ShushitSetup.exe'
    $hash = '6FBDB5C5154A86F03E6B13AF862BF0CC5886178E08813550E927E02671F7D1F8'
    if ([Environment]::OSVersion.Version.Build -lt 22000) { Write-Host 'Shushit needs Windows 11.'; return }
    $folder = Join-Path ([IO.Path]::GetTempPath()) "shushit-$([guid]::NewGuid().ToString('N'))"
    $file = Join-Path $folder 'ShushitSetup.exe'
    try {
        $null = New-Item -ItemType Directory $folder
        Write-Host 'Downloading Shushit 1.1.1...'
        Invoke-WebRequest $address -OutFile $file -UseBasicParsing
        if ((Get-FileHash $file -Algorithm SHA256).Hash -ne $hash) { throw "This isn't the file we published, so it wasn't opened. Please try again later." }
        Write-Host 'Installing...'
        # Not -Wait, because that would also wait for Shushit itself
        $setup = Start-Process $file -ArgumentList '--silent' -PassThru
        $null = $setup.Handle
        $setup.WaitForExit()
        if ($setup.ExitCode) { throw "Shushit didn't install. The installer on the website can tell you why." }
        Start-Process (Join-Path $env:LOCALAPPDATA 'Programs\Shushit\Shushit.exe')
        Write-Host "Shushit is installed. It's in the Start menu too."
    }
    catch { Write-Host $_.Exception.Message -ForegroundColor Red }
    finally { Remove-Item $folder -Recurse -Force -ErrorAction SilentlyContinue }
}
