# PowerShell utility script for Altium project creation.
# Written by Samyar Sadat Akhavi, 2027.

param(
    [Parameter(Mandatory)][string]$name,
    [Parameter(Mandatory)][string]$dest_dir,
    [string]$template = "Default_Template"
)

$ErrorActionPreference = "Stop"

$dest_dir = Join-Path $dest_dir $name
$template_path = Join-Path $PSScriptRoot $template

if (-not (Test-Path $template_path)) {
    throw "Template directory not found: $template_path"
}

if ((Test-Path $dest_dir) -and (Get-ChildItem -Path $dest_dir -Force)) {
    throw "Destination folder is not empty: $dest_dir"
}
$dest_dir = (New-Item -ItemType Directory -Path $dest_dir -Force).FullName

$edit_exts = @(".PrjPcb", ".OutJob", ".xml")

Get-ChildItem -Path $template_path -File | Where-Object { 
    $_.Extension -ne ".PrjPcbStructure" 
} | ForEach-Object {
    $file_path = Join-Path $dest_dir ($_.Name.Replace($template, $name))
    Copy-Item -LiteralPath $_.FullName -Destination $file_path -Force

    if ($edit_exts -contains $_.Extension) {
        $file = New-Object IO.StreamReader($file_path, (New-Object Text.UTF8Encoding($false)), $true)
        $text = $file.ReadToEnd()
        $enc = $file.CurrentEncoding
        $file.Close()

        [IO.File]::WriteAllText($file_path, $text.Replace($template, $name), $enc)
    }
}

Write-Host "Created project '$name' from '$template' in '$dest_dir'."
