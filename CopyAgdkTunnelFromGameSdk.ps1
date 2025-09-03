function Remove-FilesWithExtensions {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path,

        [Parameter(Mandatory = $true)]
        [string[]]$Extensions,

        [switch]$Recurse
    )

    # Normalize extensions (ensure they start with ".")
    $normalizedExts = $Extensions | ForEach-Object {
        if ($_ -notmatch '^\.') { ".$_" } else { $_ }
    }

    # Build search scope
    $items = Get-ChildItem -Path $Path -File -Recurse:$Recurse |
             Where-Object { $normalizedExts -contains $_.Extension }

    Write-Output "Deleting:"
    foreach ($item in $items) {
		Write-Output " $($item.FullName.Substring($Path.Length + 1))"
		Remove-Item -Path $item.FullName -Force
    }
}

function Copy-FoldersWithExtension {
    param(
        [Parameter(Mandatory = $true)]
        [string]$SourcePath,

        [Parameter(Mandatory = $true)]
        [string]$DestinationPath,

        [Parameter(Mandatory = $true)]
        [string[]]$Extensions  # e.g. ".txt", ".cs", "xml"
    )

    # Normalize extensions (ensure they start with ".")
    $normalizedExts = $Extensions | ForEach-Object {
        if ($_ -notmatch '^\.') { ".$_" } else { $_ }
    }

    # Find all files matching the extensions
    $files = Get-ChildItem -Path $SourcePath -Recurse -File |
             Where-Object { $normalizedExts -contains $_.Extension }

    # Extract unique parent folders
    $folders = $files | ForEach-Object { $_.Directory.FullName } | Sort-Object -Unique

    Write-Output "Copying:"
    foreach ($folder in $folders) {
        # Compute relative path
        $relativePath = $folder.Substring($SourcePath.Length).TrimStart('\','/')

        $targetFolder = Join-Path $DestinationPath $relativePath

        # Ensure destination folder exists
        if (-not (Test-Path $targetFolder)) {
            New-Item -ItemType Directory -Path $targetFolder | Out-Null
        }

        # Copy only matching files for allowed extensions
        Get-ChildItem -Path $folder -File | Where-Object { $normalizedExts -contains $_.Extension } |
            ForEach-Object {
			    Write-Output " $($_.FullName.Substring($SourcePath.Length + 1))"
                Copy-Item -Path $_.FullName -Destination $targetFolder -Force
            }
    }
}

$ScriptFolder = Split-Path -Parent $MyInvocation.MyCommand.Path
$GameSdkFolder = "D:\UnitySrc\gamesdk"
$Extensions = ".java",".cpp",".h",".hpp",".c",".cc",".xml",".inl"

Remove-FilesWithExtensions -Path "$ScriptFolder\agdk\agdktunnel\app\src" -Extensions $Extensions -Recurse
Copy-FoldersWithExtension -SourcePath "$GameSdkFolder\samples\agdktunnel\app\src" -DestinationPath "$ScriptFolder\agdk\agdktunnel\app\src" -Extensions $Extensions


