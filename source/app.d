import mss.console;

import mss.core : ComponentCategory;
import mss.core.computer : ComputerModel;
import mss.execution;
import mss.impl : StandardComponentFactory;
import mss.session;
import std.process : spawnShell, wait;

void main()
{
    auto factory = new StandardComponentFactory();
    auto input = factory.createInputManager(ord1.getModel(ComponentCategory.inputManager));
    auto output = factory.createOutputController(ord1.getModel(ComponentCategory.outputController));

    TestPlan[] plans;
    RunResult[] results;
    const(ComputerModel)[] computers = [ord1, ord2, ord3];

    output.showMessage("========= MSS =========\n");

    bool quit = false;
    while (!quit)
    {
        output.showMessage("-----------------------\n");
        output.showMessage("Choisissez une option :\n");
        output.showMessage("1. Creer un plan\n");
        output.showMessage("2. Lister les plans\n");
        output.showMessage("3. Executer un plan\n");
        output.showMessage("4. Comparer les resultats d'un plan\n");
        output.showMessage("5. Ajouter un ordinateur\n");
        output.showMessage("6. Relancer les matrices aleatoires\n");
        output.showMessage("7. Dupliquer un plan\n");
        output.showMessage("8. Afficher/exporter le bilan d'une execution\n");
        output.showMessage("0. Quitter\n");

        const choice = input.readInt("Choix : ", 0, 8);
        spawnShell("cls").wait;

        switch (choice)
        {
        case 0:
            quit = true;
            return;
        case 1:
            createPlan(input, output, plans);
            break;
        case 2:
            listPlans(output, plans);
            break;
        case 3:
            executePlan(input, output, factory, plans, computers, results);
            break;
        case 4:
            compareResults(input, output, results);
            break;
        case 5:
            createComputer(input, output, computers);
            break;
        case 6:
            redrawRandomMatrices(input, output, plans);
            break;
        case 7:
            copyPlan(input, output, plans);
            break;
        case 8:
            exportResult(input, output, results);
            break;
        default:
            break;
        }
    }
}
