# Run after recording verified Roblox image content IDs in assets/ui/manifest.json.
$projectRoot = Split-Path $PSScriptRoot -Parent
$manifest = Get-Content (Join-Path $projectRoot 'assets/ui/manifest.json') -Raw | ConvertFrom-Json
$mapping = [ordered]@{
    Gift='DailyRewards'; Shop='Shop'; Friends='Sync'; Left='PreviousLevel'
    Right='NextLevel'; Settings='Settings'; Hint='Hint'; Skip='Skip'
    IQ='IQBrain'; StarterSphere='StarterBlueSphere'
}
$sourcePath = Join-Path $projectRoot 'src/UIAssets.luau'
$source = [System.IO.File]::ReadAllText($sourcePath)
foreach ($entry in $mapping.GetEnumerator()) {
    $id = [string]$manifest.($entry.Value).assetId
    if ($id -notmatch '^rbxassetid://[1-9][0-9]*$') {
        throw ('Record a verified image content ID for '+$entry.Value+' before integration. No source was written.')
    }
    $pattern = '(?m)^(    '+$entry.Key+' = ")[^"]*(", -- .+)$'
    if (-not [regex]::IsMatch($source,$pattern)) { throw ('Mapping not found: '+$entry.Key) }
    $source = [regex]::Replace($source,$pattern,('${1}'+$id+'${2}'))
}
$source = $source.Replace('-- pending, never invented IDs. Fill from assets/ui/manifest.json after upload.',
    '-- pending, never invented IDs. IDs are recorded in assets/ui/manifest.json.')
[System.IO.File]::WriteAllText($sourcePath,$source,[System.Text.UTF8Encoding]::new($false))
Write-Output 'Updated all ten icon references. Build, synchronize and verify loading in Studio.'
