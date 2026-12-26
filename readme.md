# PSTabCompletionExtension-CSharp

![Alias expansion in the PowerShell console](readme-1.webp)

## What does it do?

Expand a PowerShell alias into its stored definition by pressing Tab. For example, `gc` becomes `Get-Content`.

## Requirements

- The .NET 10 SDK to build the project, which targets `net10.0`.
- A PowerShell host running a compatible .NET 10 runtime to load the compiled DLL. Windows PowerShell 5.1 is not supported.
- PSReadLine loaded in an interactive PowerShell console. The extension uses its key handler and buffer APIs.

## Installation

1. Open PowerShell in the `PSTabCompletionExtension-CSharp` project directory and build:

   ```powershell
   ./build.ps1
   ```

   The script asks for confirmation before generating and building files. By default, it captures aliases from the PowerShell session running the build and embeds their definitions in the DLL. Later alias changes are not synchronized automatically; rebuild to capture them.

   To use the bundled Windows alias definitions instead:

   ```powershell
   ./build.ps1 -DefaultAbbrs Windows
   ```

   Output goes to the project's `build` directory by default. To choose another directory:

   ```powershell
   ./build.ps1 -TargetLiteralPath 'C:/Tools/PSTabCompletionExtension'
   ```

   Each build overwrites `src/AbbrMarcher/constructor.cs`. Building and copying may also overwrite files with the same names in the output directory. Old output files are not deleted; remove obsolete versions yourself.

2. Copy all files from the output directory to your preferred installation directory, unless you built directly into it. Keep `Enable-AbbreviationCompletion.ps1` and `PSTabCompletionExtension-CSharp.dll` in the same directory: the script loads the DLL from its own directory.

3. Add the following to your PowerShell profile (`$PROFILE`), replacing the path with your installation directory:

   ```powershell
   Import-Module PSReadLine -ErrorAction Stop
   . 'C:/Tools/PSTabCompletionExtension/Enable-AbbreviationCompletion.ps1'
   ```

   Create the profile file and its parent directory if they do not exist. Open a new PowerShell session after saving the profile. To try the extension immediately, run the two lines above in your current interactive session.

## Usage and matching behavior

Type an alias, leave the cursor immediately after it, and press Tab. Matching is case-insensitive and requires an exact alias match.

- Only the text before the cursor, back to the most recent ordinary space (`' '`) or the start of the line, is checked. Text after the cursor is preserved.
- Only ordinary spaces delimit the text being matched. Tabs, other whitespace characters, quotation marks, and PowerShell syntax such as pipes do not act as delimiters. This is text replacement, so matching is not restricted to command positions.
- If the character immediately before the cursor is an ordinary space, alias expansion is skipped. This is by design: adding a space after an alias gives you an explicit way to avoid accidental expansion and use PSReadLine's completion instead.
- Loading the extension replaces the existing Tab key handler. When an alias matches, expansion takes priority: for example, `gc` expands to `Get-Content` instead of completing to `gci`. When no alias matches, the handler calls PSReadLine's `TabCompleteNext`; it does not invoke a previously assigned custom Tab handler.
