namespace PSTabCompletionExtension_CSharp;

public static partial class AbbrMarcher
{
    public static bool TryMarch(ref string input, ref int charCursoredPosition)
    {
        if (charCursoredPosition < 0 || charCursoredPosition >= input.Length)
        {
#if DEBUG
            if (charCursoredPosition < 0)
            {
                System.Diagnostics.Debug.WriteLine($"{TryMarch} failed because charCursoredPosition < 0");
            }
            else
            {
                System.Diagnostics.Debug.WriteLine($"{TryMarch} failed because charCursoredPosition >= input.Length");
            }
#endif
            return false;
        }
        if (input[charCursoredPosition] == ' ')
        {
#if DEBUG
            System.Diagnostics.Debug.WriteLine($"{TryMarch} failed because input[charCursoredPosition] == ' '");
#endif
            return false;
        }

        ReadOnlySpan<char> preCursor = input.AsSpan(start: 0, length: charCursoredPosition + 1);
        int start = preCursor.LastIndexOf(' ') + 1;
        ReadOnlySpan<char> abbreviation = preCursor[start..];
        int length = abbreviation.Length;
        if (_abbrs.GetAlternateLookup<ReadOnlySpan<char>>().TryGetValue(abbreviation, out string? replacement))
        {
            input = input.Remove(start, length).Insert(start, replacement);
            charCursoredPosition += replacement.Length - length;
            return true;
        }
#if DEBUG
        System.Diagnostics.Debug.WriteLine($"{TryMarch} failed because Replacement Not Founded");
#endif
        return false;
    }

}
