using System.Reflection.Emit;
using Microsoft.VisualBasic;

namespace PSTabCompletionExtension_CSharp;




public static partial class AbbrMarcher
{
    public enum ErrorLevel
    {
        Ignore,
        WriteToErrorButContinue,
        ResetAndThrowAError
    }


    private static bool TryAddAlias(string name, string definition)
    {
        if (_abbrs.TryAdd(name, definition))
        {
            return true;
        }
        else // name exsits
        {
            if (_abbrs[name] == definition)
            {
                return true;
            }
            else // _abbrs[name] != definition
            {
                return false;
            }
        }
    }

    // add 
    public static void AddNewAliases(string[] names, string[] definitions, ErrorLevel errorLevel = ErrorLevel.ResetAndThrowAError)
    {
        #region argument checking
        if (names.Length != definitions.Length)
        {
            string message = $"arguments for {nameof(AddNewAliases)} is invalid because length is not the same";

            if (errorLevel == ErrorLevel.ResetAndThrowAError)
            {
                throw new ArgumentException(message);
            }
            if (errorLevel == ErrorLevel.WriteToErrorButContinue)
            {
                Console.Error.WriteLine(message);
            }
            return;
        }

        if (names.Distinct(_abbrs.Comparer).Count() != names.Length)
        {
            string message = $"arguments for {nameof(AddNewAliases)} is invalid because {nameof(names)} contains multiple same members";
            if (errorLevel == ErrorLevel.ResetAndThrowAError)
            {
                throw new ArgumentException(message);
            }
            if (errorLevel == ErrorLevel.WriteToErrorButContinue)
            {
                Console.Error.WriteLine(message);
            }
            return;
        }

        if (names.Contains(""))
        {
            string message = $"arguments for {nameof(AddNewAliases)} is invalid because {nameof(names)} contains a empty string";
            if (errorLevel == ErrorLevel.ResetAndThrowAError)
            {
                throw new ArgumentException(message);
            }
            if (errorLevel == ErrorLevel.WriteToErrorButContinue)
            {
                Console.Error.WriteLine(message);
            }
            return;
        }

        if (definitions.Contains(""))
        {
            string message = $"arguments for {nameof(AddNewAliases)} is invalid because {nameof(definitions)} contains a empty string";
            if (errorLevel == ErrorLevel.ResetAndThrowAError)
            {
                throw new ArgumentException(message);
            }
            if (errorLevel == ErrorLevel.WriteToErrorButContinue)
            {
                Console.Error.WriteLine(message);
            }
            return;
        }

        #endregion argument checking



        var aliases = names.Zip(definitions);
        if (errorLevel == ErrorLevel.ResetAndThrowAError)
        {
            Dictionary<string, string> backup = new(_abbrs, StringComparer.InvariantCultureIgnoreCase);
            // check if all alias are valid
            foreach (var (name, definition) in aliases)
            {
                if (!TryAddAlias(name, definition))
                {
                    _abbrs=backup;
                    throw new ArgumentException($"an abbreviation for '{name}' is found", nameof(names));
                }
            }
        }
        else if (errorLevel == ErrorLevel.WriteToErrorButContinue)
        {
            foreach (var (name, definition) in aliases)
            {
                if (!TryAddAlias(name, definition))
                    Console.Error.WriteLine($"Alias '{name}' already exists.");
            }
        }
        else if (errorLevel == ErrorLevel.Ignore)
        {
            foreach (var (name, definition) in aliases)
                TryAddAlias(name, definition);
        }
    }

}
