#Requires -Version 5.1
<#
.SYNOPSIS
    Installs the VS Code extensions recommended for working with CodeStyle.

.DESCRIPTION
    Idempotent installer: extensions that are already present are skipped.
    The extension list is kept in sync with Merge/vscode_extensions.md and
    Merge/templates/vscode.extensions.json.

.PARAMETER IncludeOptional
    Also install optional extensions (Markdown helpers, spell checking,
    coverage visualization, Git helpers).

.PARAMETER DryRun
    Show what would be installed without changing the system.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File .\install-vscode-extensions.ps1 -DryRun

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File .\install-vscode-extensions.ps1 -IncludeOptional
#>
[CmdletBinding()]
param(
    [switch]$IncludeOptional,
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$RequiredExtensions = @(
    @{ Id = 'EditorConfig.EditorConfig';      Purpose = 'apply .editorconfig rules' }
    @{ Id = 'tamasfe.even-better-toml';       Purpose = 'edit and validate pyproject.toml' }
    @{ Id = 'redhat.vscode-yaml';             Purpose = 'validate pre-commit and CI YAML' }
    @{ Id = 'DavidAnson.vscode-markdownlint'; Purpose = 'lint Markdown documentation' }
    @{ Id = 'charliermarsh.ruff';             Purpose = 'ruff format / ruff check' }
    @{ Id = 'matangover.mypy';                Purpose = 'mypy type checking' }
    @{ Id = 'ms-python.python';               Purpose = 'Python interpreter and pytest' }
    @{ Id = 'ms-python.vscode-pylance';       Purpose = 'Python language server' }
)

$OptionalExtensions = @(
    @{ Id = 'yzhang.markdown-all-in-one';                    Purpose = 'Markdown TOC, lists and tables' }
    @{ Id = 'streetsidesoftware.code-spell-checker';         Purpose = 'spell checking (English)' }
    @{ Id = 'streetsidesoftware.code-spell-checker-russian'; Purpose = 'spell checking (Russian)' }
    @{ Id = 'ryanluker.vscode-coverage-gutters';             Purpose = 'visualize pytest-cov reports' }
    @{ Id = 'ms-vscode.makefile-tools';                      Purpose = 'Makefile support' }
    @{ Id = 'usernamehw.errorlens';                          Purpose = 'inline diagnostics' }
    @{ Id = 'eamodio.gitlens';                               Purpose = 'Git history and blame' }
)

function Resolve-CodeCli {
    $command = Get-Command -Name code -ErrorAction SilentlyContinue
    if ($null -eq $command) {
        Write-Host 'ERROR: VS Code CLI "code" was not found in PATH.' -ForegroundColor Red
        Write-Host 'In VS Code run: Shell Command: Install ''code'' command in PATH' -ForegroundColor Yellow
        Write-Host 'Then restart the terminal and run this script again.' -ForegroundColor Yellow
        exit 1
    }
}

function Get-InstalledExtensionIds {
    $ids = @()
    foreach ($line in @(& code --list-extensions)) {
        $id = "$line".Trim()
        if ($id) {
            $ids += $id
        }
    }
    return $ids
}

Resolve-CodeCli

$selected = @($RequiredExtensions)
if ($IncludeOptional) {
    $selected = @($selected + $OptionalExtensions)
}

$installed = @(Get-InstalledExtensionIds)
$present = @($selected | Where-Object { $installed -contains $_.Id })
$missing = @($selected | Where-Object { $installed -notcontains $_.Id })

Write-Host ''
Write-Host 'CodeStyle: VS Code extension setup' -ForegroundColor Cyan
Write-Host ('Extensions selected: {0}; already installed: {1}; missing: {2}' -f $selected.Count, $present.Count, $missing.Count)

if ($missing.Count -eq 0) {
    Write-Host 'Nothing to do: all selected extensions are already installed.' -ForegroundColor Green
    exit 0
}

if ($DryRun) {
    Write-Host ''
    Write-Host 'Dry run: the following extensions would be installed:' -ForegroundColor Yellow
    foreach ($ext in $missing) {
        Write-Host ('  {0}  ({1})' -f $ext.Id, $ext.Purpose)
    }
    Write-Host ''
    Write-Host 'No changes were made.' -ForegroundColor Yellow
    exit 0
}

$failed = @()
foreach ($ext in $missing) {
    Write-Host ('Installing {0} ({1}) ...' -f $ext.Id, $ext.Purpose)
    & code --install-extension $ext.Id | ForEach-Object { Write-Host ('  {0}' -f $_) }
    if ($LASTEXITCODE -ne 0) {
        $failed += $ext.Id
        Write-Host ('  FAILED: {0}' -f $ext.Id) -ForegroundColor Red
    }
}

$installedAfter = @(Get-InstalledExtensionIds)
$stillMissing = @($selected | Where-Object { $installedAfter -notcontains $_.Id })

Write-Host ''
Write-Host ('Verification: {0} of {1} selected extensions are present.' -f ($selected.Count - $stillMissing.Count), $selected.Count)

if ($stillMissing.Count -gt 0) {
    Write-Host 'Still missing:' -ForegroundColor Red
    foreach ($ext in $stillMissing) {
        Write-Host ('  {0}' -f $ext.Id)
    }
    Write-Host 'Check the Marketplace access, proxy or VS Code version and retry.' -ForegroundColor Yellow
    exit 1
}

Write-Host 'Done. Reload the VS Code window if the extensions are not visible.' -ForegroundColor Green
exit 0
