module mss.execution.test_plan;

import mss.core.matrix : InputMatrix;
import mss.execution.plan_step;
import mss.execution.plan_state;
import mss.execution.operation_type : OperationType;
import mss.core.matrix : AcquisitionMode, Matrix, MatrixRules;
import std.random : uniform;

class TestPlan
{
    this(const string name) pure nothrow
    {
        _name = name;
    }

    void addInput(InputMatrix input) nothrow
    {
        _inputs ~= input;
        touch();
    }

    void addStep(PlanStep step) nothrow
    {
        _steps ~= step;
        touch();
    }

    void touch() nothrow
    {
        ++_revision;
        _state = PlanState.draft;
    }

    void setReady()
    {
        _state = PlanState.ready;
    }

    InputMatrix[] unusedInputs() const
    {
        bool[string] used;
        foreach (step; _steps)
        {
            foreach (name; step.getInputNames())
            {
                used[name] = true;
            }
        }

        InputMatrix[] result;
        foreach (input; _inputs)
        {
            if (input.getName() !in used)
            {
                result ~= input;
            }
        }
        return result;
    }

    void redraw()
    {
        InputMatrix[] inputs;
        bool redrawn = false;

        foreach (input; _inputs)
        {
            if (input.getMode() != AcquisitionMode.random)
            {
                inputs ~= input;
                continue;
            }

            immutable size = input.getSize();
            auto values = new long[][](size, size);
            foreach (ref row; values)
            {
                foreach (ref value; row)
                {
                    value = uniform(MatrixRules.minValue, MatrixRules.maxValue + 1);
                }
            }
            inputs ~= input.withValues(Matrix.of(values));
            redrawn = true;
        }

        _inputs = inputs;

        if (redrawn)
        {
            // On modifie les références des étapes
            PlanStep[] steps;
            foreach (step; _steps)
            {
                // dfmt off
                steps ~= new PlanStep(
                    step.getPosition(),
                    step.getOperation(),
                    step.getInputNames(),
                    step.getResultName()
                );
                // dfmt on
            }
            _steps = steps;
        }

        touch();
    }

    TestPlan copyAs(const string name)
    {
        auto copy = new TestPlan(name);
        foreach (input; _inputs)
        {
            copy.addInput(input);
        }
        foreach (step; _steps)
        {
            copy.addStep(step);
        }
        return copy;
    }

    TestPlan copyAs()
    {
        return copyAs(_name ~ " (copie)");
    }

    string getName() const pure nothrow
    {
        return _name;
    }

    int getRevision() const pure nothrow
    {
        return _revision;
    }

    PlanState getState() const pure nothrow
    {
        return _state;
    }

    InputMatrix[] getInputs() const pure nothrow
    {
        return deepCopyArray!InputMatrix(_inputs);
    }

    PlanStep[] getSteps() const pure nothrow
    {
        return deepCopyArray!PlanStep(_steps);
    }

private:
    string _name;
    int _revision;
    InputMatrix[] _inputs;
    PlanStep[] _steps;
    PlanState _state;
}

private T[] deepCopyArray(T)(const T[] values)
{
    T[] result;
    foreach (i, value; values)
    {
        result ~= value;
    }
    return result;
}

unittest
{
    auto plan = new TestPlan("Original");
    plan.addInput(new InputMatrix("A", Matrix.of([[1, 2], [3, 4]]),
            AcquisitionMode.manual, "console"));
    plan.addInput(new InputMatrix("B", Matrix.of([[5, 6], [7, 8]]),
            AcquisitionMode.manual, "console"));
    plan.addStep(new PlanStep(1, OperationType.sum, ["A"], "total"));

    assert(plan.unusedInputs().length == 1);
    assert(plan.unusedInputs()[0].getName() == "B");

    auto copy = plan.copyAs("Copie");
    assert(copy.getName() == "Copie");
    assert(copy.getInputs().length == 2);
    assert(copy.getSteps().length == 1);
}
