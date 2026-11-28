# MSS - DEV B

> Simulateur de performance de systèmes virtuels

## Outils

- Exécution : `dub run` (ou juste `dub`)
- Tests : `dub test` (avec le flag `--coverage` pour avoir les fichiers de couverture de tests)
- Formatage : `dub run dfmt -- -i source`
- Lint : `dub lint`

## Fonctionnalites disponibles

- Creation, duplication et liste des plans de test.
- Acquisition manuelle, CSV ou aleatoire des matrices.
- Execution des operations addition, soustraction, multiplication, rotation et somme.
- Ordinateurs ORD1, ORD2 et ORD3 ainsi que la creation d'ordinateurs personnalises.
- Relancement des matrices aleatoires d'un plan.
- Comparaison des couts pour une meme revision d'un plan.
- Affichage et export du bilan dans `mss-bilan.txt`.

## Validation rapide

```powershell
dub test
dub run
```

Dans le menu, ouvrir les options 5 a 8 pour tester respectivement les ordinateurs
personnalises, le relancement aleatoire, la duplication de plan et l'export du bilan.

## Licence

MSS est sous licence GPLv3 et été développé par Aloïs BOURGEOIS, Eric-Nicolas BRIEAU et Loan ROHOU.