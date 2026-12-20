# webapp-education (`webapp-edu`)

Paquet RPM source générant des **webapps éducatives autonomes** pour Firefox, basées sur le profil isolé sans barre de navigation de [`webapp-manager`](https://copr.fedorainfracloud.org/coprs/arrera-software/arrera-blue/).

Les paquets compilés sont publiés sur le dépôt Copr [`arrera-software/education-suite`](https://copr.fedorainfracloud.org/coprs/arrera-software/education-suite/).

## Webapps incluses

| Paquet RPM | Nom | URL | Icône |
| --- | --- | --- | --- |
| `webapp-sugarizer` | Sugarizer | https://try.sugarizer.org/ | `webapp-sugarizer.png` |
| `webapp-calculatice` | Calcul@TICE | https://calculatice.ac-lille.fr/ | `webapp-calculatice.png` |
| `webapp-blockly-games` | Blockly Games | https://blockly.games/ | `webapp-blockly-games.png` |
| `webapp-leconjugueur` | Le Conjugueur | https://leconjugueur.lefigaro.fr/ | `webapp-leconjugueur.png` |

## Installation

Activer les deux dépôts Copr requis (`arrera-blue` fournit `webapp-manager`, `education-suite` fournit les webapps) :

```bash
sudo dnf copr enable arrera-software/arrera-blue
sudo dnf copr enable arrera-software/education-suite
```

Puis installer les webapps souhaitées :

```bash
sudo dnf install webapp-sugarizer webapp-calculatice webapp-blockly-games webapp-leconjugueur
```

## Fonctionnement

Chaque sous-paquet (`noarch`) dépend de `firefox` et `webapp-manager` et installe trois fichiers :

- `/usr/bin/webapp-<slug>` : script lanceur qui initialise un profil Firefox isolé dans `~/.local/share/ice/firefox/<codename>` à partir de `/usr/share/webapp-manager/firefox/profile`, masque la barre de navigation et les onglets via `chrome/userChrome.css`, puis lance Firefox avec `--no-remote` et une classe de fenêtre dédiée (`WebApp-<codename>`).
- `/usr/share/applications/webapp-<slug>.desktop` : entrée de menu dans la catégorie `Education`.
- `/usr/share/pixmaps/webapp-<slug>.png` : icône de l'application.

## Structure du dépôt

- `webapp-edu.spec` : fichier spec RPM générant l'ensemble des sous-paquets.
- `webapp-*.png` : icônes utilisées comme sources (`Source0`, `Source1`, etc.).

## Ajouter une nouvelle webapp

1. Ajouter l'icône `webapp-<slug>.png` à la racine du dépôt.
2. Dans `webapp-edu.spec` :
   - Déclarer la nouvelle source `SourceN: webapp-<slug>.png`.
   - Ajouter les blocs `%package -n webapp-<slug>` et `%description -n webapp-<slug>`.
   - Appeler la fonction `create_webapp` dans `%install`.
   - Ajouter la section `%files -n webapp-<slug>`.
   - Incrémenter `Version` ou `Release` et compléter `%changelog`.

## Construction locale

Générer le SRPM (depuis le dossier du dépôt) :

```bash
rpmbuild -bs --define "_sourcedir $(pwd)" --define "_srcrpmdir $(pwd)" webapp-edu.spec
```

Ou envoyer directement sur Copr via `copr-cli` :

```bash
copr-cli build arrera-software/education-suite webapp-edu-*.src.rpm
```

## Licence

MIT
