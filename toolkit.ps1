<#
.SYNOPSIS
    Nerdy Neighbor / Nerd Industries — script launcher menu ("easy button").
.DESCRIPTION
    Run in an ELEVATED (admin) PowerShell console:

        irm toolkit.nerdyneighbor.net | iex

    Shows a numbered menu of every shop script. Pick a number and it runs the
    matching `irm <url> | iex` for you — no typing long URLs.
.NOTES
    - Most targets #Requires -RunAsAdministrator, so run from an admin console.
    - This launcher itself needs no elevation; it just delegates.
    - The menu is the ONLY source of truth for what's deployed — edit this table to
      add/remove entries, push to GitHub, and it's live (GitHub Contents API proxy).
#>

# Force TLS 1.2 (matches every individual script)
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# ---------------------------------------------------------------
# The menu.  Number = what the user types.  Url = the irm target.
# Sub = a nested [ordered] table, shown as a submenu (e.g. RustDesk).
# Keep this table in sync with live deployments.
# ---------------------------------------------------------------
$Scripts = [ordered]@{
    '1'  = @{ Name = 'OpenSSH — install (LAN-locked, our key)';     Url = 'https://openssh.nerdyneighbor.net' }
    '2'  = @{ Name = 'OpenSSH — uninstall (clean removal)';          Url = 'https://openssh-uninstall.nerdyneighbor.net' }
    '3'  = @{ Name = 'Malwarebytes — install';                        Url = 'https://mbam.nerdyneighbor.net' }
    '4'  = @{ Name = 'Malwarebytes — uninstall';                      Url = 'https://mbam-uninstall.nerdyneighbor.net' }
    '5'  = @{ Name = 'Windows System Repair (live progress)';        Url = 'https://repair.nerdyneighbor.net' }
    '6'  = @{ Name = 'Edge — lock search to Google/DuckDuckGo';      Url = 'https://edge.nerdyneighbor.net' }
    '7'  = @{ Name = 'MTR — packet-loss monitor';                     Url = 'https://mtr.nerdyneighbor.net/mtr.ps1' }
    '8'  = @{ Name = 'RustDesk  >';                                  Sub = [ordered]@{
        '1' = @{ Name = 'RustDesk — customer install';         Url = 'https://rustdesk.nerdyneighbor.net' }
        '2' = @{ Name = 'RustDesk — shop/tech install (perm password)'; Url = 'https://rustdesk-shop.nerdyneighbor.net' }
        '3' = @{ Name = 'RustDesk — uninstall';                Url = 'https://rustdesk-uninstall.nerdyneighbor.net' }
        '4' = @{ Name = 'RustDesk — convert shop to customer'; Url = 'https://rustdesk-convert.nerdyneighbor.net' }
    } }
    '9'  = @{ Name = 'Remote Access Audit — check for remote-access software'; Url = 'https://audit.nerdyneighbor.net' }
    '10' = @{ Name = 'Convert Windows to Pro';                           Url = 'https://winpro.nerdyneighbor.net' }
    '11' = @{ Name = 'Install Ublock Lite on all browsers';                  Url = 'https://ublock.nerdyneighbor.net' }
    '12' = @{ Name = 'Chris Titus WinUtil';                                  Url = 'https://christitus.com/win' }
    '13' = @{ Name = 'Massgrave';                                            Url = 'https://get.activated.win' }
    '14' = @{ Name = 'Slow Disk Optimizer (Only Run on eMMC/HDD)';         Url = 'https://slowdisk.nerdyneighbor.net' }
    '15' = @{ Name = 'Remove third-party antivirus (McAfee/Norton/etc)';     Url = 'https://avremove.nerdyneighbor.net' }
    '16' = @{ Name = 'Clear PowerShell history';                      Cmd = 'Clear-History; Remove-Item (Get-PSReadLineOption).HistorySavePath -Force -ErrorAction SilentlyContinue' }
}

function Show-Menu($Items, [string]$Title, [bool]$IsSub) {
    Write-Host ''
    Write-Host '  ============================================' -ForegroundColor Cyan
    Write-Host ('    {0}' -f $Title)                            -ForegroundColor Cyan
    Write-Host '  ============================================' -ForegroundColor Cyan
    Write-Host ''
    foreach ($k in $Items.Keys) {
        Write-Host ('    {0,2}. {1}' -f $k, $Items[$k].Name)
    }
    Write-Host ''
    if ($IsSub) { Write-Host '     b. Back' -ForegroundColor DarkGray }
    Write-Host '     q. Quit' -ForegroundColor DarkGray
    Write-Host ''
}

function Invoke-Item($Item) {
    Write-Host ''
    Write-Host ('  >>> {0}' -f $Item.Name) -ForegroundColor Green
    if ($Item.Cmd) {
        Write-Host ('  >>> {0}' -f $Item.Cmd) -ForegroundColor Green
        Write-Host ''
        Invoke-Expression $Item.Cmd
    }
    else {
        Write-Host ('  >>> irm {0} | iex' -f $Item.Url) -ForegroundColor Green
        Write-Host ''
        irm $Item.Url | iex
    }
}

# --- interactive? -----------------------------------------------
# Entries with a Sub table open a submenu ('b' goes back to the main menu).
if (-not [Console]::IsInputRedirected) {
    $items = $Scripts; $title = 'NERD TOOLKIT  —  pick a script to run'; $isSub = $false
    while ($true) {
        Show-Menu $items $title $isSub
        $prompt = if ($isSub) { '  Enter a number (b = back, q = quit)' } else { '  Enter a number (or q)' }
        $pick = (Read-Host $prompt).Trim()
        if ($pick -match '^[qQ]$' -or ([string]::IsNullOrWhiteSpace($pick) -and -not $isSub)) {
            Write-Host '  Exiting.' -ForegroundColor DarkGray
            break
        }
        if ($isSub -and ($pick -match '^[bB]$' -or [string]::IsNullOrWhiteSpace($pick))) {
            $items = $Scripts; $title = 'NERD TOOLKIT  —  pick a script to run'; $isSub = $false
            continue
        }
        if ($items.Contains($pick)) {
            $item = $items[$pick]
            if ($item.Sub) {
                $items = $item.Sub; $title = ('NERD TOOLKIT  —  {0}' -f ($item.Name -replace '\s*>$', '')); $isSub = $true
                continue
            }
            Invoke-Item $item
            break
        }
        Write-Host ('  "{0}" is not a valid option.' -f $pick) -ForegroundColor Yellow
    }
}
else {
    Show-Menu $Scripts 'NERD TOOLKIT  —  pick a script to run' $false
    Write-Host '  Non-interactive input detected — run this interactively to pick a script.' -ForegroundColor Yellow
}
