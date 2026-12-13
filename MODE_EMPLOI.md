# PassLoot Forever - Mode d'emploi

[English](USER_GUIDE.md) | Français

PassLoot Forever joue **à votre place** Besoin, Désenchantement, Cupidité ou Passer quand un objet tombe en groupe,
selon des règles que vous écrivez une fois pour toutes. Un souci, une idée ? Dites-le-moi !

## 1. Installation

1. Fermez le jeu.
2. Décompressez l'archive et copiez le dossier **PassLootForever** dans le dossier **AddOns** de votre client
   WoW Forever (là où se trouvent vos autres addons).
3. Lancez le jeu. Dans l'écran de sélection du personnage, vérifiez que « PassLoot Forever » est coché dans la liste des addons.

## 2. Premier lancement : à faire avant tout

1. Tapez **/plf diag** dans le chat. L'addon vérifie que les fonctions de jet de butin existent sur votre client.
   Si une ligne est en rouge (« missing »), faites une capture d'écran et envoyez-la moi : c'est la chose la plus utile pour moi.
2. Pour voir les éventuelles erreurs, tapez **/console scriptErrors 1** (à remettre à 0 ensuite si les fenêtres d'erreur vous gênent).
3. Tapez **/plf** pour ouvrir la fenêtre. L'addon est aussi accessible via **Options > onglet AddOns > PassLoot Forever** ou par le **bouton de la minicarte** (clic gauche).

L'addon est en anglais par défaut, et entièrement traduit en français sur les clients en français (frFR).

## 3. Créer sa première règle (2 minutes)

Exemple : **passer automatiquement sur tous les objets gris et blancs.**

1. Onglet **Règles**, bouton **Nouvelle règle**. Tapez un nom, par exemple « Passer sur le gris et blanc ».
2. Dans **Action**, cliquez sur **Passer** (le bouton devient doré).
3. Cliquez sur **+ Ajouter une condition**, choisissez **Qualité**, puis choisissez **Médiocre** dans la liste.
4. Ajoutez une deuxième condition **Qualité** et choisissez **Commun**.
5. C'est tout : la règle s'applique aux objets de qualité médiocre **ou** commune.

Quelques points à retenir :

- **Plusieurs actions** peuvent être cochées : l'addon prend la première que le jeu propose, dans l'ordre
  Besoin, puis Désenchantement, puis Cupidité, puis Passer. Aucune action cochée = vous jouez à la main.
- **Plusieurs conditions du même type** (deux « Qualité ») : une seule suffit (**OU**).
  **Des types différents** (Qualité + Niveau d'objet) : toutes doivent être vraies (**ET**).
- **Inclure / Exclure** : « Exclure » veut dire « sauf si cette condition est vraie ».
- **Ordre des règles** : elles sont lues de haut en bas, **la première qui correspond décide**. Placez les règles
  précises en haut et les règles générales en bas (boutons Monter / Descendre).
- La case à gauche de chaque règle l'active ou la désactive. Cinq règles d'exemple sont fournies, désactivées.
- Une règle **sans condition s'applique à tous les objets** : un avertissement rouge s'affiche alors.
- Pour viser **un objet précis**, utilisez la condition **ID d'objet** : tapez son numéro, faites Maj + clic sur l'objet pendant
  que la case est sélectionnée, ou déposez-le depuis vos sacs. Le nom de l'objet s'affiche entre parenthèses dès que l'ID est valide.
  Ajoutez la condition plusieurs fois pour viser plusieurs objets (une seule suffit).

### Exemples : les recettes

Deux règles toutes prêtes sont fournies (désactivées) dans l'onglet **Règles**, et vous pouvez les refaire vous-même :

- **Besoin sur les recettes que je n'ai pas apprises** : une condition **Statut de la recette** = *Pas encore apprise, de mon métier*.
- **Passer sur les recettes déjà apprises ou d'un autre métier** : deux conditions **Statut de la recette**, *Déjà apprise* **ou** *Pas de mon métier* (une seule suffit).

Le statut de la recette ne s'applique qu'aux recettes : inutile d'ajouter « Type d'objet = Recette » (vous pouvez le faire si vous préférez).
Dans « Type d'objet », **Armure - Divers** regroupe les colliers, capes, anneaux et bijoux (les capes ne sont pas dans « Tissu »).
Attention aux faux amis : **Artisanat - Éléments** contient les pièces d'ingénierie (boulons, tubes...), alors que **Artisanat - Élémentaire**
contient les composants élémentaires (Feu élémentaire, Essence d'eau...). Les gemmes comme l'Œil de tigre sont dans **Artisanat**.
Pour savoir où se trouve un objet, passez-le dans l'onglet **Tester** : la ligne « Type d'objet » donne l'entrée exacte de la liste.
L'addon lit ce que le jeu affiche sur l'objet (« Déjà connu ») et compare avec vos métiers. Il ne regarde pas votre niveau de métier :
une recette de votre métier trop difficile pour l'instant est quand même « pas encore apprise, de mon métier ».
Les livres de classe (type « Livre » : livre, codex, tome...) ne comptent comme étant de votre métier que si votre classe peut les apprendre : l'addon lit leur ligne « Classes : », et un livre d'une autre classe compte comme « pas de mon métier ».

### Exemple : d'autres règles dans les champs de bataille

Pour jouer autrement dans un type d'endroit (champs de bataille, raids...), créez une règle avec la condition **Type d'instance**
(= *Champ de bataille*, par exemple) et l'action voulue, puis placez-la **en haut de la liste** avec **Monter** :
comme la première règle qui correspond décide, elle passe avant toutes vos autres règles à cet endroit, et celles-ci s'appliquent partout ailleurs.
Aucune action cochée = vous jouez à la main à cet endroit.

### Le score de stats : « est-ce mieux que mon équipement ? »

La condition **Gain de score de stats vs équipé** compare l'objet qui tombe avec celui que vous portez au même emplacement,
**stat par stat**, et pas seulement par niveau d'objet. Chaque stat a un poids selon votre classe et votre spécialité
(par exemple pour un guerrier Armes : Force ×1, Endurance ×0,25, DPS de l'arme ×3...). L'addon additionne « valeur × poids »
pour les deux objets et donne l'écart en pourcentage.

- Choisissez votre spécialité avec le bouton **Score** de l'onglet **Tester** (retenu pour chaque personnage).
- Exemple de règle : **Utilisable par ma classe** = *Oui, tout de suite* + **Gain de score de stats vs équipé** > *10 %* → Besoin.
- Un emplacement vide compte toujours comme une amélioration. Bagues et bijoux : comparaison avec le moins bon des deux.
  Arme à deux mains : comparaison avec arme principale + main gauche.
- Les enchantements de votre équipement et les effets spéciaux (« Équipé : ... ») ne sont pas comptés : vérifiez vos règles dans l'onglet **Tester**,
  qui affiche le score et le détail de chaque stat.

![Onglet Règles : la liste des règles à gauche, la règle sélectionnée à droite (actions et conditions).](screenshots/regles.jpg)

## 4. Tester sans risque

Avant de vous fier à une règle, ouvrez l'onglet **Test**, faites **Maj + clic** sur un objet
(dans vos sacs, sur votre personnage, sur un lien du chat...) comme pour le mettre dans le chat, ou **glissez-le** dans la zone
de saisie : le test se lance tout seul. Vous pouvez aussi taper son numéro puis cliquer sur **Tester**. L'addon indique quelle règle
correspondrait, pourquoi les autres ne correspondent pas, et ce qui serait joué, **sans rien jouer pour de vrai**.
Il affiche aussi le **type** de l'objet (tel qu'il apparaît dans la liste « Type d'objet ») et son **ID**.
Même chose en chat : `/plf test <lien>` (la fenêtre s'ouvre avec `/plf`, ou via **Options > onglet AddOns > PassLoot Forever**, ou le bouton de la minicarte).

![Onglet Tester : Maj + clic sur un objet, le résultat s'affiche aussitôt.](screenshots/tester.jpg)

## 5. Les autres onglets

- **Options** : profils (un par personnage, avec Nouveau / Dupliquer / Supprimer / Exporter / Importer), mode silencieux (pas de message dans le chat),
  taille de la fenêtre, bouton de la minicarte (afficher / masquer), texte des messages, et **Afficher dans** : l'onglet de chat
  où s'affichent les messages de PassLoot (retenu par personnage). Les deux cases « Confirmer automatiquement » (liaison et désenchantement)
  sont **décochées par défaut** : cochez-les seulement si vous êtes sûr de vos règles.
- **Partager un profil** (onglet Options) : **Exporter** affiche un texte déjà sélectionné ; faites **Ctrl+C**
  et envoyez-le à un ami (Discord, fichier texte...). Pour le récupérer : **Importer**, collez le texte avec **Ctrl+V**,
  cliquez sur **Importer** et choisissez un nom. Un **nouveau profil** est créé et sélectionné : vos profils existants
  ne sont jamais modifiés. Pratique aussi pour garder une sauvegarde de vos règles.
- **Partager une seule règle** (onglet Règles) : le bouton **Exporter** à côté du nom de la règle donne le texte de cette règle,
  à copier de la même façon. Pour l'ajouter : **Importer** sous la liste des règles, collez le texte, cliquez sur **Importer**.
  La règle est ajoutée **à la fin de votre profil actuel, désactivée** : vérifiez-la, puis cochez sa case pour l'utiliser.
  Cet Importer accepte aussi le texte d'un profil entier : toutes ses règles s'ajoutent aux vôtres, désactivées, sans créer de profil.
- **Journal** : les derniers jets automatiques de la session, avec la règle qui a décidé. Survolez un objet pour le voir.
- **Barres de jet** (onglet Options, colonne de droite) : voir la partie suivante.

![Onglet Options : profils (avec Exporter / Importer), réglages, barres de jet et messages du chat.](screenshots/options.jpg)

## 6. Les barres de jet

Une option à activer dans l'onglet **Options**, colonne **Barres de jet** : **Afficher les barres de jet personnalisées**
(désactivée par défaut). Une barre apparaît alors pour chaque objet joué dans votre groupe, **à la place** de la fenêtre de jet du jeu :

- **l'icône de l'objet** : survolez-la pour voir l'infobulle de l'objet, **Maj + clic** pour mettre son lien dans le chat, **clic droit** pour masquer la barre.
  Le reste de la barre laisse passer les clics vers le jeu (caméra, ciblage) : seuls l'icône et les quatre choix réagissent à la souris ;
- **ce que PassLoot a joué** et la règle qui a décidé (« à vous de choisir » si la règle vous laisse la main), ou votre choix une fois fait ;
  puis le **temps restant** ;
- **les quatre choix** (Besoin, Cupidité, Désenchantement, Passer) avec le **nombre de joueurs** derrière chacun. Survolez un choix
  pour voir les noms, aux couleurs de leur classe, et leur score une fois tiré. **Un choix en couleur se clique** pour le jouer ;
  un choix grisé n'est plus possible (vous avez déjà choisi, ou le jet est terminé) ; un choix sombre n'est pas proposé par le jeu
  (son infobulle dit pourquoi) ;
- **à la fin du jet** : le gagnant avec son choix et son score (« Gagnant : Morvan (Besoin, 87) »), « Vous avez gagné » ou
  « Tout le monde a passé. ». Une petite croix ferme la barre tout de suite.

Les réglages, dans la même colonne :

- **Aussi pour les jets automatiques** (coché par défaut) : décochez-le pour ne voir que les objets que PassLoot vous laisse jouer.
- **Résultat affiché** : combien de temps une barre reste à l'écran une fois le jet terminé, de 0 (elle disparaît aussitôt)
  à 30 secondes (8 par défaut). **Maj + clic** sur − ou + : 5 secondes d'un coup.
- **Déplacer les barres** (ou `/plf bars move`) : une barre de titre apparaît ; faites-la glisser, puis cliquez sur **Verrouiller**.

La fenêtre de jet du jeu revient pour un objet dont vous masquez la barre avant d'avoir choisi, et pour tous les jets en cours
si vous désactivez les barres. Quand vous jouez en cliquant sur une barre, les confirmations du jeu (« cet objet sera lié... »)
s'affichent comme d'habitude : elles ne sont jamais confirmées automatiquement pour ces clics.

![Barres de jet : le nombre de joueurs derrière chaque choix, puis le gagnant avec son score.](screenshots/barres.jpg)

## 7. Commandes

| Commande | Effet |
|---|---|
| `/plf` | ouvrir ou fermer la fenêtre (aussi via **Options > onglet AddOns > PassLoot Forever** ou le bouton de la minicarte) |
| `/plf minimap` | afficher ou masquer le bouton de la minicarte |
| `/plf on`, `/plf off` | activer ou désactiver l'addon (interrupteur général) |
| `/plf test <lien ou numéro>` | voir ce qui serait joué |
| `/plf profile <nom>` | changer de profil |
| `/plf diag` | vérifier les fonctions disponibles sur votre client |
| `/plf bars` | afficher ou masquer les barres de jet |
| `/plf bars move` | déplacer les barres de jet |
| `/plf rolls` | les derniers jets de groupe de la session (qui a choisi quoi, gagnant) |
| `/plf tip <objet>` | afficher l'infobulle de l'objet telle que l'addon la lit (utile pour signaler un problème) |
| `/plf debug` | afficher des messages de débogage, et garder un journal des jets de groupe (utile pour signaler un problème) |

En cas de doute en plein donjon : **/plf off** et vous reprenez la main immédiatement (ou décochez « Addon activé » dans la fenêtre, ouverte par **Options > onglet AddOns > PassLoot Forever** ou le bouton de la minicarte).

## 8. Ce qu'il faut me signaler

- Un jet qui ne se fait pas, ou un mauvais choix : envoyez le lien de l'objet, la règle concernée et le résultat de
  l'onglet **Test**.
- Un message d'erreur rouge : une capture d'écran complète.
- Un problème d'affichage (texte coupé, bouton qui ne répond pas) : une capture d'écran et votre taille d'écran.
- Le résultat de **/plf diag**.
- Un souci avec les barres de jet (gagnant faux, compteurs vides...) : tapez **/plf debug**, faites quelques jets en groupe,
  puis envoyez-moi le fichier `PassLootForever.lua` du dossier `WTF/Account/<votre compte>/SavedVariables` du jeu.
  Retapez **/plf debug** ensuite pour l'arrêter.

## Bon à savoir

- **Utilisable par ma classe** tient compte des armures et armes que votre classe sait porter, de votre niveau, et des
  restrictions de classe que le jeu écrit en rouge sur l'objet (« Classes : ... »).
- Quand une information est illisible (objet pas encore chargé, par exemple), les conditions concernées **ne correspondent pas** :
  l'addon ne devine jamais, et vous gardez la main sur le jet.
- Chaque jet automatique est **vérifié** : le message de PassLoot n'apparaît qu'une fois le jet confirmé par le jeu. Si le jeu ne
  le confirme pas, l'addon réessaie une fois, puis affiche un avertissement en rouge : vérifiez alors la fenêtre de jet.
- Le bouton de la minicarte se déplace en le faisant glisser ; il se masque dans l'onglet **Options** ou avec `/plf minimap`.
- Les anciennes règles de l'addon PassLoot d'origine ne sont pas reprises.

---
PassLoot Forever, par **Doel**. D'après PassLoot, par nebula169. Addon d'origine sur CurseForge : <https://www.curseforge.com/wow/addons/pass-loot>.
