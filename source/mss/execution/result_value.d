module mss.execution.result_value;

import mss.core.matrix : Matrix;

// Cette structure permet d'avoir soit une matrice, soit un entier.
// Au début nous utilisions une structure tierce, Either, mais elle ne
// permettait pas d'accéder directement à ses valeurs.
struct ResultValue
{
    this(const Matrix matrix) pure nothrow
    {
        _matrix = matrix;
        _kind = ResultKind.matrix;
    }

    this(long value) pure nothrow
    {
        _value = value;
        _kind = ResultKind.integer;
    }

    ResultKind getKind() const pure nothrow
    {
        return _kind;
    }

    const(Matrix) getMatrix() const pure nothrow
    {
        return _matrix;
    }

    long getInteger() const pure nothrow
    {
        return _value;
    }

    bool isMatrix() const pure nothrow
    {
        return _kind == ResultKind.matrix;
    }

    bool isInteger() const pure nothrow
    {
        return _kind == ResultKind.integer;
    }

    bool opEquals(const ResultValue other) const
    {
        if (_kind != other._kind)
        {
            return false;
        }
        if (_kind == ResultKind.matrix)
        {
            return _matrix == other._matrix;
        }
        return _value == other._value;
    }

private:
    union
    {
        const(Matrix) _matrix;
        long _value;
    }

    ResultKind _kind;
}

enum ResultKind
{
    matrix,
    integer
}
