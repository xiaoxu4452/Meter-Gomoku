<#
  publish-release.ps1 - publish an installer so the site keeps tracking the newest build.

  Why this exists
  ---------------
  The site's download buttons are pinned to

      https://github.com/xiaoxu4452/Meter-Gomoku/releases/latest/download/MeterGomoku-Setup.exe

  which GitHub resolves to the newest release on its own. That only works while the
  asset keeps the constant name "MeterGomoku-Setup.exe": a version inside the file
  name (MeterGomoku-Setup-4.523.exe) breaks it, and a version inside the URL breaks
  it again the moment a new release appears.

  So: upload the installer under the constant name, put the version in the tag and in
  the release title.

  Usage
  -----
    # publish
    .\publish-release.ps1 -Installer "C:\...\MeterGomoku-Setup-4.53.exe" -Tag 4.53

    # check what the site serves right now
    .\publish-release.ps1 -Check

  -Tag accepts 4.53, v4.53 or 4.523; a leading "v" is dropped. -Title defaults to
  "Meter Gomoku <Tag>". Pass -NotesFile for Markdown release notes.
#>
[CmdletBinding()]
param(
  [string]$Installer,
  [string]$Tag,
  [string]$Title,
  [string]$NotesFile,
  [switch]$Prerelease,
  [switch]$Check
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$Repo      = 'xiaoxu4452/Meter-Gomoku'
$AssetName = 'MeterGomoku-Setup.exe'
$Stable    = "https://github.com/$Repo/releases/latest/download/$AssetName"

# Release notes are full of CJK; gh writes UTF-8 but PowerShell 5.1 decodes a
# pipeline with the console code page. A cmd.exe redirect keeps the bytes and the
# JSON is read back explicitly as UTF-8. (Start-Process cannot be used here: this
# machine carries both HTTPS_PROXY and https_proxy, which its env copy rejects.)
function Get-Releases {
  $tmp = Join-Path $env:TEMP ('mg-rel-' + [guid]::NewGuid().ToString('N') + '.json')
  $cmdLine = 'gh api "repos/' + $Repo + '/releases?per_page=10" > "' + $tmp + '" 2>nul'
  & cmd.exe /c $cmdLine | Out-Null
  $raw = ''
  if (Test-Path -LiteralPath $tmp) {
    $raw = [System.IO.File]::ReadAllText($tmp, [System.Text.Encoding]::UTF8)
    Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
  }
  if (-not $raw) { return $null }
  return ($raw | ConvertFrom-Json)
}

function Get-LatestAsset {
  $rels = Get-Releases
  if (-not $rels) { return $null }
  foreach ($r in $rels) {
    if ($r.draft) { continue }
    # Same ranking the page uses: constant name, then any .exe, then an archive.
    $best = $null
    foreach ($a in $r.assets) {
      if (-not $a.browser_download_url) { continue }
      if ($a.name -notmatch '(?i)\.(exe|7z|zip|rar|tar|tgz)$') { continue }
      if ($a.name -eq $AssetName) { $best = $a; break }
      if (-not $best) { $best = $a }
      elseif ($a.name -match '(?i)\.exe$' -and $best.name -notmatch '(?i)\.exe$') { $best = $a }
    }
    if ($best) {
      return [pscustomobject]@{
        Tag = $r.tag_name; Title = $r.name; Name = $best.name
        Size = [int64]$best.size; Url = $best.browser_download_url
      }
    }
  }
  return $null
}

function Show-Status {
  Write-Host ''
  Write-Host "stable url : $Stable"
  $code = & curl.exe -s -I -L -o NUL -w '%{http_code}' --max-time 30 $Stable 2>$null
  if ($code -eq '200') {
    Write-Host "  resolved : HTTP 200  (the newest release carries $AssetName)"
  } else {
    Write-Host "  resolved : HTTP $code  <-- broken; the newest release is missing $AssetName"
  }
  $a = Get-LatestAsset
  if ($a) {
    Write-Host ("latest     : tag {0}  '{1}'  {2:N1} MB  asset {3}" -f $a.Tag, $a.Title, ($a.Size / 1MB), $a.Name)
    if ($a.Name -ne $AssetName) {
      Write-Host ("WARNING    : newest asset is '{0}', not '{1}'." -f $a.Name, $AssetName)
      Write-Host '             The page repairs itself via the API, but that needs api.github.com.'
      Write-Host '             Re-upload it under the constant name to keep the plain link working.'
    }
  } else {
    Write-Host 'latest     : no published release with an .exe or archive'
  }
  Write-Host ("releases   : https://github.com/{0}/releases" -f $Repo)
  Write-Host ''
}

if ($Check) { Show-Status; exit 0 }

if (-not $Installer) { throw '-Installer is required (or run with -Check).' }
if (-not (Test-Path -LiteralPath $Installer)) { throw "installer not found: $Installer" }
if ($Installer -notmatch '(?i)\.exe$') { throw 'the installer must be an .exe.' }
if (-not $Tag) { throw '-Tag is required, e.g. -Tag 4.53' }

$Tag = ($Tag -replace '^[vV]', '').Trim()
if ($Tag -notmatch '^\d+(\.\d+){1,3}$') { throw "tag must look like 4.53 (got '$Tag')." }
if (-not $Title) { $Title = "Meter Gomoku $Tag" }

& gh auth status 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'gh is not authenticated.' }

# Stage under the constant name so the uploaded asset never carries a version.
$stage = Join-Path $env:TEMP ('mg-release-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $stage -Force | Out-Null
$staged = Join-Path $stage $AssetName
Copy-Item -LiteralPath $Installer -Destination $staged -Force

$hash = (Get-FileHash -LiteralPath $staged -Algorithm SHA256).Hash.ToLower()
$size = (Get-Item -LiteralPath $staged).Length
Write-Host ("staged     : {0:N1} MB  sha256 {1}" -f ($size / 1MB), $hash)

$notes = $null
if ($NotesFile) {
  if (-not (Test-Path -LiteralPath $NotesFile)) { throw "notes file not found: $NotesFile" }
  $notes = (Resolve-Path -LiteralPath $NotesFile).Path
}

$ghArgs = @('release', 'create', $Tag, $staged, '-R', $Repo, '--title', $Title)
if ($notes)      { $ghArgs += @('--notes-file', $notes) }
if ($Prerelease) { $ghArgs += '--prerelease' }

& gh @ghArgs
if ($LASTEXITCODE -ne 0) { throw "gh release create failed ($LASTEXITCODE)." }

Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue
Show-Status
