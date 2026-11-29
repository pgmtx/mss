module mss.impl.console_input_manager;

import mss.core.component : InputManager;
import mss.core.error : MssException;
import mss.core.matrix;
import mss.core.weight : ComponentModel;
import std.conv : ConvException, to;
import std.stdio : readfln, write, writeln;

class ConsoleInputManager : InputManager
{
    this(ComponentModel model)
    {
        _model = model;
    }

    override string readLine(const string prompt)
    {
        string result;
        while (true)
        {
            write(prompt);
            readfln("%s", &result);
            try
            {
                MatrixRules.checkName(result);
                break;
            }
            catch (MssException e)
            {
                writeln(e.msg);
            }
        }
        return result;
    }

    override int readInt(const string prompt, int min, int max)
    {
        int result;
        while (true)
        {
            write(prompt);
            try
            {
                readfln("%d", &result);
            }
            // si l'entrée n'est pas un nombre
            catch (ConvException)
            {
                result = max + 1;
            }

            if (min <= result && result <= max)
            {
                break;
            }
            writeln("Veuillez entrer une valeur entre ", min, " et ", max);
        }
        return result;
    }

    override Matrix readCsv(const string path)
    {
        import mss.core.error : UnreadableFileException;
        import std.algorithm : map, canFind;
        import std.array : array;
        import std.csv : CSVException, csvReader;
        import std.exception : enforce;
        import std.file : FileException, readText;
        import std.string : split, splitLines, strip;

        string content;
        try
        {
            content = readText(path);
        }
        catch (FileException)
        {
            throw new UnreadableFileException("impossible de lire le fichier " ~ path);
        }

        // On retire le BOM (Byte Mark Order)
        if (content.length >= 3 && content[0 .. 3] == "\xEF\xBB\xBF")
        {
            content = content[3 .. $];
        }

        enforce!UnreadableFileException(!content.canFind('"'),
                "des guillemets ont été trouvés dans le fichier " ~ path);

        long[][] values;
        foreach (line; content.splitLines)
        {
            long[] row;
            foreach (field; line.split(","))
            {
                immutable token = field.strip();
                enforce!UnreadableFileException(token != "",
                        "impossible d'analyser le fichier " ~ path);

                long value;
                try
                {
                    value = to!long(token);
                }
                catch (ConvException)
                {
                    throw new UnreadableFileException("impossible d'analyser le fichier " ~ path);
                }

                MatrixRules.checkValue(value);
                row ~= value;
            }
            values ~= row;
        }

        return Matrix.of(values);
    }

    override Matrix enterMatrix(const string name, MatrixSize size)
    {
        import std.format : format;

        auto values = new long[][](size, size);
        foreach (i, ref row; values)
        {
            foreach (j, ref value; row)
            {
                immutable prompt = format("%s(%d,%d) = ", name, i + 1, j + 1);
                value = readInt(prompt, MatrixRules.minValue, MatrixRules.maxValue);
            }
        }
        return Matrix.of(values);
    }

    override Matrix generateRandom(MatrixSize size)
    {
        import std.random : uniform;

        auto values = new long[][](size, size);
        foreach (i, ref row; values)
        {
            foreach (j, ref value; row)
            {
                value = uniform(MatrixRules.minValue, MatrixRules.maxValue + 1);
            }
        }
        return Matrix.of(values);
    }

    override Matrix acquire(InputMatrix input)
    {
        return input.getMatrix();
    }

    override ComponentModel getModel() const
    {
        return _model;
    }

    private ComponentModel _model;
}
