module mss.execution.operation_type;

import mss.execution.result_value;

enum OperationType
{
    addition = 1,
    substraction = 2,
    multiplication = 3,
    rotation = 4,
    sum = 5
}

int getArity(OperationType type)
{
    switch (type)
    {
    case OperationType.addition: .. case OperationType.multiplication:
        return 2;
    default:
        return 1;
    }
}

ResultKind getResultKind(OperationType type)
{
    if (type == OperationType.sum)
    {
        return ResultKind.integer;
    }
    return ResultKind.matrix;
}
