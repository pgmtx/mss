module mss.console;

import mss.core;
import mss.execution;
import mss.impl : StandardComponentFactory;
import mss.session;
import std.algorithm : canFind;
import std.file : write;
import std.format : format;
import std.process : spawnShell, wait;

void createPlan(InputManager input, OutputController output, ref TestPlan[] plans)
{
    output.showMessage("=== Creation du plan ===\n");
    const name = input.readLine("Nom du plan : ");
    auto plan = new TestPlan(name);

    try
    {
        const matrixNames = generateMatrices(input, output, plan);
        managePlanSteps(input, output, plan, matrixNames);
        PlanValidator.validate(plan);
    }
    catch (MssException e)
    {
        output.showError(e);
        output.showMessage("\nPlan non ajoute.\n");
        return;
    }

    plans ~= plan;
    output.showMessage("Plan cree.\n");
}

private string[] generateMatrices(InputManager input, OutputController output, TestPlan plan)
{
    bool addAnotherMatrix = true;
    string[] matrixNames;

    while (addAnotherMatrix)
    {
        string matrixName;
        while (matrixName == "")
        {
            matrixName = input.readLine("Nom de la matrice : ");
            if (matrixNames.canFind(matrixName))
            {
                output.showMessage("Erreur : la matrice " ~ matrixName ~ " existe deja\n");
                matrixName = "";
            }
        }

        output.showMessage("\nMode : 1. Manuel  2. CSV  3. Aleatoire\n");
        const modeChoice = input.readInt("Choix : ", 1, 3);

        Matrix matrix;
        AcquisitionMode mode;
        string source;

        if (modeChoice == 2)
        {
            mode = AcquisitionMode.csv;
            source = input.readLine("Chemin du fichier CSV : ");
            matrix = input.readCsv(source);
            output.showMatrix(matrixName, matrix);
        }
        else
        {
            output.showMessage("\nTaille : 1. 2x2  2. 4x4  3. 8x8  4. 16x16\n");
            const sizeChoice = input.readInt("Choix : ", 1, 4);
            spawnShell("cls").wait;

            MatrixSize size;
            switch (sizeChoice)
            {
            case 1:
                size = MatrixSize.s2;
                break;
            case 2:
                size = MatrixSize.s4;
                break;
            case 3:
                size = MatrixSize.s8;
                break;
            default:
                size = MatrixSize.s16;
                break;
            }

            if (modeChoice == 1)
            {
                mode = AcquisitionMode.manual;
                source = "console";
                matrix = input.enterMatrix(matrixName, size);
            }
            else
            {
                mode = AcquisitionMode.random;
                source = "aleatoire";
                matrix = input.generateRandom(size);
                output.showMatrix(matrixName, matrix);
            }
        }

        plan.addInput(new InputMatrix(matrixName, matrix, mode, source));
        matrixNames ~= matrixName;

        addAnotherMatrix = input.readInt("Ajouter une autre matrice ? 1. Oui  0. Non : ", 0, 1) == 1;
        if (addAnotherMatrix)
        {
            spawnShell("cls").wait;
        }
    }

    return matrixNames;
}

private void managePlanSteps(InputManager input, OutputController output,
        TestPlan plan, const string[] matrixNames)
{
    string[] usedNames = matrixNames.dup;
    string[] availableMatrixNames = matrixNames.dup;
    bool addAnotherStep = true;
    int position = 1;

    while (addAnotherStep)
    {
        output.showMessage(
                "\nOperation : 1. Addition  2. Soustraction  3. Multiplication\n"
                ~ "            4. Rotation  5. Somme\n");

        const operationChoice = input.readInt("Choix : ", 1, 5);
        const operation = cast(OperationType) operationChoice;
        const arity = getArity(operation);
        string[] inputNames;

        if (arity == 1)
        {
            inputNames ~= getMatrixName(input, output,
                    "Nom de la matrice d'entree : ", availableMatrixNames);
        }
        else
        {
            inputNames ~= getMatrixName(input, output,
                    "Nom de la premiere matrice d'entree : ", availableMatrixNames);
            inputNames ~= getMatrixName(input, output,
                    "Nom de la seconde matrice d'entree : ", availableMatrixNames);
        }

        string resultName;
        while (resultName == "")
        {
            resultName = input.readLine("Nom du resultat : ");
            if (usedNames.canFind(resultName))
            {
                output.showMessage("La matrice " ~ resultName ~ " existe deja\n");
                resultName = "";
            }
        }

        plan.addStep(new PlanStep(position, operation, inputNames, resultName));
        usedNames ~= resultName;

        if (getResultKind(operation) == ResultKind.matrix)
        {
            availableMatrixNames ~= resultName;
        }

        ++position;
        addAnotherStep = input.readInt("Ajouter une autre etape ? 1. Oui  0. Non : ", 0, 1) == 1;
    }
}

string getMatrixName(InputManager input, OutputController output,
        const string prompt, const string[] matrixNames)
{
    string name;
    while (name == "")
    {
        name = input.readLine(prompt);
        if (!matrixNames.canFind(name))
        {
            output.showMessage("Matrice " ~ name ~ " introuvable\n");
            name = "";
        }
    }
    return name;
}

void executePlan(InputManager input, OutputController output, StandardComponentFactory factory,
        TestPlan[] plans, const(ComputerModel)[] computers, ref RunResult[] results)
{
    if (plans.length == 0)
    {
        output.showMessage("Aucun plan a executer.\n");
        return;
    }

    listPlans(output, plans);
    const planIndex = input.readInt("Plan a executer : ", 1, cast(int) plans.length) - 1;

    output.showMessage("Ordinateurs disponibles :\n");
    foreach (i, computer; computers)
    {
        output.showMessage(format("%d. %s\n", i + 1, computer.describe()));
    }
    const modelChoice = input.readInt("Choix : ", 1, cast(int) computers.length);
    const model = computers[modelChoice - 1];

    try
    {
        auto result = PlanRunner.run(plans[planIndex], model, factory);
        results ~= result;

        output.showMessage("Execution terminee : " ~ statusName(result.getStatus()) ~ "\n");
        output.showMessage(format("Cout total : %d\n", result.getLog().getTotal()));
        output.showMessage(format("Derniere etape terminee : %d\n", result.getLastCompletedStep()));
    }
    catch (MssException e)
    {
        output.showError(e);
    }
}

void listPlans(OutputController output, const TestPlan[] plans)
{
    if (plans.length == 0)
    {
        output.showMessage("Aucun plan.\n");
        return;
    }

    foreach (i, plan; plans)
    {
        // dfmt off
        output.showMessage(format(
            "%d. %s | revision %d\n", i+1, plan.getName(), plan.getRevision())
        );
        // dfmt on
    }
}

const(ComputerModel) selectModel(int modelChoice)
{
    switch (modelChoice)
    {
    case 1:
        return ord1;
    case 2:
        return ord2;
    default:
        return ord3;
    }
}

void compareResults(InputManager input, OutputController output, RunResult[] results)
{
    if (results.length == 0)
    {
        output.showMessage("Aucun resultat a comparer\n");
        return;
    }

    if (results.length < 2)
    {
        output.showMessage("Il faut au moins deux executions pour comparer.\n");
        return;
    }

    output.showMessage("Executions enregistrees :\n");
    foreach (i, result; results)
    {
        // dfmt off
        output.showMessage(format(
            "%d. %s revision %d | %s | cout %d\n",
            i+1,
            result.getPlanName(),
            result.getPlanRevision(),
            statusName(result.getStatus()),
            result.getLog().getTotal(),
        ));
        // dfmt on
    }

    const selected = input.readInt("Selectionne une execution pour choisir le plan : ",
            1, cast(int) results.length) - 1;

    const reference = results[selected];
    if (reference.getStatus() != RunStatus.done)
    {
        output.showMessage("L'execution selectionnee ne peut pas servir de reference.\n");
        return;
    }

    RunResult[] comparable;

    foreach (result; results)
    {
        if (!(result.getPlanName() == reference.getPlanName()
                && result.getPlanRevision() == reference.getPlanRevision()
                && result.getStatus() == RunStatus.done))
        {
            continue;
        }

        if (!reference.outputsMatch(result))
        {
            // dfmt off
            output.showMessage(format(
                "%s : sorties non concordantes; execution exclue du classement.\n",
                result.getComputerName()
            ));
            // dfmt on
            continue;
        }

        comparable ~= result;
    }

    if (comparable.length < 2)
    {
        output.showMessage("Pas assez d'executions pour cette revision.\n");
        return;
    }

    auto comparison = Comparison(comparable);
    const ranking = comparison.ranking();
    size_t rank = 0;
    long previousCost = 0;

    output.showMessage("Classement par cout croissant :\n");
    // dfmt off
    foreach (i, result; ranking)
    {
        const cost = result.getLog().getTotal();
        if (i == 0 || cost != previousCost)
        {
            rank = i + 1;
        }

        output.showMessage(format(
            "%d. %s | cout %d\n",
            rank,
            result.getComputerName(),
            cost
        ));

        previousCost = cost;
    }

    foreach (group; comparison.ties())
    {
        output.showMessage(format(
            "Egalite entre %d executions, cout %d\n",
            group.length,
            group[0].getLog().getTotal(),
        ));
    }
    // dfmt on
}

string statusName(RunStatus status)
{
    final switch (status)
    {
    case RunStatus.done:
        return "terminee";
    case RunStatus.nonCompliant:
        return "non conforme";
    case RunStatus.incomplete:
        return "incomplete";
    }
}

void createComputer(InputManager input, OutputController output,
        ref const(ComputerModel)[] computers)
{
    const name = input.readLine("Nom de l'ordinateur : ");
    if (name.length == 0)
    {
        output.showMessage("Le nom ne peut pas etre vide.\n");
        return;
    }

    try
    {
        const processingUnit = createCustomComponent(input, name ~ "-UT",
                ComponentCategory.processingUnit);
        const memory = createCustomComponent(input, name ~ "-MEM", ComponentCategory.memory);
        const inputManagerModel = createCustomComponent(input, name ~ "-ENT",
                ComponentCategory.inputManager);
        const outputControllerModel = createCustomComponent(input,
                name ~ "-SOR", ComponentCategory.outputController);

        computers ~= new ComputerModel(name, processingUnit, memory,
                inputManagerModel, outputControllerModel, false);
        output.showMessage("Ordinateur ajoute.\n");
    }
    catch (MssException e)
    {
        output.showError(e);
    }
}

ComponentModel createCustomComponent(InputManager input, const string name,
        ComponentCategory category)
{
    int[Action] weights;
    Action[] actions;

    final switch (category)
    {
    case ComponentCategory.processingUnit:
        actions = [
            Action.puAdd, Action.puSubstract, Action.puMultiply, Action.puSwap,
            Action.puSum
        ];
        break;
    case ComponentCategory.memory:
        actions = [
            Action.memLoadBlock, Action.memWriteBlock, Action.memStoreMatrix2,
            Action.memStoreMatrix4, Action.memStoreMatrix8,
            Action.memStoreMatrix16
        ];
        break;
    case ComponentCategory.inputManager:
        actions = [
            Action.inManualCsv2, Action.inManualCsv4, Action.inManualCsv8,
            Action.inManualCsv16, Action.inRandom2, Action.inRandom4,
            Action.inRandom8, Action.inRandom16
        ];
        break;
    case ComponentCategory.outputController:
        actions = [
            Action.outTraceStep, Action.outMatrix2, Action.outMatrix4,
            Action.outMatrix8, Action.outMatrix16, Action.outScalar
        ];
        break;
    }

    foreach (action; actions)
    {
        weights[action] = input.readInt(format("Poids %s : ", action),
                WeightTable.minWeight, WeightTable.maxWeight);
    }
    return new ComponentModel(name, new WeightTable(category, weights), false);
}

void redrawRandomMatrices(InputManager input, OutputController output, TestPlan[] plans)
{
    if (plans.length == 0)
    {
        output.showMessage("Aucun plan.\n");
        return;
    }
    listPlans(output, plans);
    const index = input.readInt("Plan a redessiner : ", 1, cast(int) plans.length) - 1;
    plans[index].redraw();
    output.showMessage("Matrices aleatoires relancees; plan passe en brouillon.\n");
}

void copyPlan(InputManager input, OutputController output, ref TestPlan[] plans)
{
    if (plans.length == 0)
    {
        output.showMessage("Aucun plan.\n");
        return;
    }
    listPlans(output, plans);
    const index = input.readInt("Plan a dupliquer : ", 1, cast(int) plans.length) - 1;
    const name = input.readLine("Nom de la copie : ");
    if (name.length == 0)
    {
        output.showMessage("Le nom ne peut pas etre vide.\n");
        return;
    }
    plans ~= plans[index].copyAs(name);
    output.showMessage("Plan duplique.\n");
}

void exportResult(InputManager input, OutputController output, RunResult[] results)
{
    if (results.length == 0)
    {
        output.showMessage("Aucun resultat.\n");
        return;
    }
    foreach (i, result; results)
    {
        output.showMessage(format("%d. %s / %s / revision %d\n", i + 1,
                result.getPlanName(), result.getComputerName(), result.getPlanRevision()));
    }
    const index = input.readInt("Execution : ", 1, cast(int) results.length) - 1;
    immutable path = input.readLine("Fichier (mss-bilan.txt) : ");

    immutable report = buildReport(results[index]);
    output.showMessage(report);
    try
    {
        write(path.length == 0 ? "mss-bilan.txt" : path, report);
        output.showMessage("\nBilan exporte.\n");
    }
    catch (Exception)
    {
        output.showMessage("\nImpossible d'exporter le bilan.\n");
    }
}

string buildReport(const RunResult result)
{
    import std.conv : to;

    string report = "BILAN D'EXECUTION MSS\n";
    report ~= "Plan : " ~ result.getPlanName() ~ "\n";
    report ~= "Revision : " ~ to!string(result.getPlanRevision()) ~ "\n";
    report ~= "Ordinateur : " ~ result.getComputerName() ~ "\n";
    report ~= "Statut : " ~ statusName(result.getStatus()) ~ "\n";
    report ~= "Derniere etape : " ~ to!string(result.getLastCompletedStep()) ~ "\n\n";
    report ~= "TRACE :\n";

    foreach (entry; result.getLog().getEntries())
    {
        report ~= format("#%d [%s] %s | poids %d | cumul %d\n", entry.number,
                entry.component, entry.context, entry.weight, entry.total);
    }

    report ~= "\nSOUSTOTAUX :\n";
    foreach (subtotal; result.getLog().subtotals())
    {
        report ~= format("[%s] %s | %d x %d | %d\n", subtotal.component,
                to!string(subtotal.action), subtotal.count, subtotal.unitWeight, subtotal.amount);
    }
    report ~= "\nPOIDS TOTAL : " ~ to!string(result.getLog().getTotal()) ~ "\n";
    return report;
}
