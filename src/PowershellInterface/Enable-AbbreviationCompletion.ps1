Add-Type -Path (Join-Path $PSScriptRoot 'PSTabCompletionExtension-CSharp.dll' -ErrorAction Stop) -ErrorAction Stop
#Import-Module PSReadLine -ErrorAction Stop


Set-PSReadLineKeyHandler -Key Tab -BriefDescription ExpandAbbreviation -ErrorAction Stop -ScriptBlock {
    param($key, $arg)
    $line = $null
    $cursor = 0

    [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)
    $cursor=$cursor-1
    $length=$line.Length
    $IsSucceeded = [PSTabCompletionExtension_CSharp.AbbrMarcher]::TryMarch([ref]$line, [ref]$cursor)

    if ($IsSucceeded) {
        [Microsoft.PowerShell.PSConsoleReadLine]::Replace(0,$length, $line)
        [Microsoft.PowerShell.PSConsoleReadLine]::SetCursorPosition($cursor+1)
    } else {
        [Microsoft.PowerShell.PSConsoleReadLine]::TabCompleteNext($key, $arg)
    }
}
