module mss.impl.console_input_manager;

import mss.core.component : InputManager;
import mss.core.error : MssException;
import mss.core.matrix;
import mss.core.weight : ComponentModel;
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
        import std.conv : ConvException;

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
        import std.algorithm : map;
        import std.array : array;
        import std.csv : CSVException, csvReader;
        import std.file : FileException, readText;

        long[][] values;
        try
        {
            import std.stdio;

            writeln("avant readtext");
            immutable content = readText(path);
            writeln("apres readtext");
            values = csvReader!long(content).map!(r => r.array).array;
            foreach (row; values)
            {
                foreach (value; row)
                {
                    MatrixRules.checkValue(value);
                }
            }
        }
        catch (FileException)
        {
            throw new UnreadableFileException("impossible de lire le fichier " ~ path);
        }
        catch (CSVException)
        {
            throw new UnreadableFileException("impossible d'analyser le fichier " ~ path);
        }

        auto result = Matrix.of(values);
        return result;
    }

    override Matrix enterMatrix(MatrixSize size)
    {
        import std.format : format;

        auto values = new long[][](size, size);
        foreach (i, ref row; values)
        {
            foreach (j, ref value; row)
            {
                immutable prompt = format("M(%d,%d) = ", i + 1, j + 1);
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
