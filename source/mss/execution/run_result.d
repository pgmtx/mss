module mss.execution.run_result;

import mss.core.trace : ExecutionLog;
import mss.core.error : MssException;
import mss.core.matrix : Matrix;
import mss.execution.run_status;
import optional : Optional;

struct RunResult
{
    this(const string planName, const string computerName, int planRevision,
            RunStatus status, ExecutionLog log, int lastCompletedStep, StepOutput[] outputs) pure nothrow
    {
        _planName = planName;
        _computerName = computerName;
        _planRevision = planRevision;
        _status = status;
        _log = log;
        _lastCompletedStep = lastCompletedStep;
        _outputs = outputs.dup;
    }

    this(const string planName, const string computerName, int planRevision, RunStatus status,
            ExecutionLog log, int lastCompletedStep, MssException exception, StepOutput[] outputs) pure nothrow
    {
        _planName = planName;
        _computerName = computerName;
        _planRevision = planRevision;
        _status = status;
        _log = log;
        _lastCompletedStep = lastCompletedStep;
        _exception = exception;
        _outputs = outputs.dup;
    }

    bool outputsMatch(const RunResult other) const nothrow
    {
        import std.algorithm : all, map;
        import std.range : zip;

        if (_outputs.length != other._outputs.length)
        {
            return false;
        }

        // dfmt off
        return zip(_outputs, other._outputs)
            .map!(a => a[0].matches(a[1]))
            .all!();
        // dfmt on
    }

    string getPlanName() const pure nothrow
    {
        return _planName;
    }

    int getPlanRevision() const pure nothrow
    {
        return _planRevision;
    }

    RunStatus getStatus() const pure nothrow
    {
        return _status;
    }

    const(ExecutionLog) getLog() const pure nothrow
    {
        return _log;
    }

    int getLastCompletedStep() const pure nothrow
    {
        return _lastCompletedStep;
    }

    string getComputerName() const pure nothrow
    {
        return _computerName;
    }

private:
    StepOutput[] _outputs;
    string _planName;
    string _computerName;
    int _planRevision;
    RunStatus _status;
    ExecutionLog _log;
    int _lastCompletedStep;
    Optional!MssException _exception;
}

struct StepOutput
{
    this(int position, const string resultName, const Matrix value)
    {
        _position = position;
        _resultName = resultName;
        _kind = StepOutputKind.matrix;
        _matrix = value.copy();
    }

    this(int position, const string resultName, long value)
    {
        _position = position;
        _resultName = resultName;
        _kind = StepOutputKind.scalar;
        _scalar = value;
    }

    bool matches(const StepOutput other) const nothrow
    {
        if (_position != other._position || _resultName != other._resultName || _kind != other
                ._kind)
        {
            return false;
        }
        if (_kind == StepOutputKind.matrix)
        {
            return _matrix == other._matrix;
        }
        return _scalar == other._scalar;
    }

private:
    int _position;
    string _resultName;
    StepOutputKind _kind;
    Matrix _matrix;
    long _scalar;
}

enum StepOutputKind
{
    matrix,
    scalar
}
