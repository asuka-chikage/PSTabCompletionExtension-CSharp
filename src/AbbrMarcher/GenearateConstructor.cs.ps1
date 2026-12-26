param (
    [ValidateSet('Windows', 'CurrentSession')]
    [string]$DefaultAbbrs = 'CurrentSession'
)

. (Join-Path $PSScriptRoot 'PSFunctions.ps1')

[System.Collections.Generic.Dictionary[string, string]]$allAlias = switch ($DefaultAbbrs) {
    'Windows' {
        Get-WindowsAlias
    }
    'CurrentSession' {
        Get-CurrentAlias
    }
}
$allAliasInString = ($allAlias.GetEnumerator() | ForEach-Object {
        ' ' * 12 + ('{{ "{0}", "{1}" }}' -f $_.Key, $_.Value)
    }) -join ",$([System.Environment]::NewLine)"

$construtor = @"
namespace PSTabCompletionExtension_CSharp;

public static partial class AbbrMarcher
{
    static AbbrMarcher()
    {
        _abbrs= new Dictionary<string, string>(ConstValues.DictionaryCapacity, StringComparer.InvariantCultureIgnoreCase)
        {
$allAliasInString
        };

    }
}
"@

$construtor
