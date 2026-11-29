# MSS - DEV B

> Simulateur de performance de systèmes virtuels

## Fonctionnalités disponibles

- Création, duplication et liste des plans de test.
- Acquisition manuelle, CSV ou aléatoire des matrices.
- Execution des opérations addition, soustraction, multiplication, rotation et somme.
- Ordinateurs ORD1, ORD2 et ORD3 ainsi que la création d'ordinateurs personnalisés.
- Relancement des matrices aléatoires d'un plan.
- Comparaison des coûts pour une même revision d'un plan.
- Affichage et export du bilan dans `mss-bilan.txt`.

## Validation rapide

```powershell
dub test
dub run
```

Dans le menu, ouvrir les options 5 à 8 pour tester respectivement les ordinateurs
personnalisés, le relancement aléatoire, la duplication de plan et l'export du bilan.

## Licence

MSS est sous licence GPLv3 et a été développé par Aloïs BOURGEOIS, Eric-Nicolas BRIEAU et Loan ROHOU.