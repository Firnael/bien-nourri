<img src="logo.png" alt="" width="96" align="right">

# BienNourri

Addon WoW Forever : rend lisible la ligne « Utiliser : » des nourritures, boissons, potions et
pierres de soins. Ce qu'elles rendent et le buff Bien nourri tiennent en quelques mots, avec une
icône, au lieu d'un paragraphe vert.

```
Utiliser (assis) : [cuisse] 1054 PV en 27 s
[fromage] +12 Pêche, +5 % XP · 15 min
(1 s de recharge.)

Utiliser : [fiole rouge] 280-360 PV
```

## Fonctionnalités

- **Ce qui est rendu, en bref** : « Rend 841 points de vie en 27 sec. » devient « 841 PV en
  27 s », « Rend 455 à 585 points de mana. » devient « 455-585 mana ». PV en vert, mana en bleu,
  avec une icône : cuisse ou eau pour ce qui se consomme assis, fiole rouge ou bleue pour les
  potions et pierres de soins.
- **« (assis) »** à côté de « Utiliser » remplace la phrase sur la position assise.
- **Le buff Bien nourri sur une ligne dorée** : son bonus et celui d'XP, et sa durée (« +15
  Endurance, +5 % XP · 15 min »). Une tournure non reconnue garde la phrase du jeu.
- **Maj** affiche le texte du jeu, même enfoncée pendant que l'infobulle est ouverte.
- Les élixirs et les autres objets ne changent pas.
- **Client français seulement** : sur un autre client, l'addon ne fait rien.

## Installation

1. Copier le dossier `BienNourri` dans `<dossier du jeu>/_forever_/Interface/AddOns/`.
2. Relancer le jeu.

Pour développer depuis le dépôt sans copie, un lien suffit (macOS) :

```sh
ln -sfn ~/git/perso/wow-addons/bien-nourri/BienNourri "/Applications/World of Warcraft/_forever_/Interface/AddOns/BienNourri"
```

## Développement

Lua 5.1, comme le jeu.

```sh
luacheck .                                    # 0 avertissement attendu
luajit tests/samples.lua BienNourri/Core.lua  # rendu des textes d'exemple, couleurs et icônes en balises
```

## Licence

MIT, voir [LICENSE](LICENSE).
