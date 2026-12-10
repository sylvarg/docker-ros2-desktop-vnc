# jazzy-webots-tb3-ned2

Cette variante part de l'image [`jazzy-webots-tb3`](../jazzy-webots-tb3/README.md).
Elle ajoute MoveIt 2, le contrôleur de trajectoire ROS 2 et le pilote officiel
Niryo, avec la description et la configuration MoveIt du Ned2. Les paquets
Niryo sont chargés automatiquement avant le workspace du TP.

## Construire et lancer

Depuis la racine du dépôt, sous macOS ou Linux :

```sh
bash jazzy-webots-tb3-ned2/build.sh
```

Sous Windows PowerShell :

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\jazzy-webots-tb3-ned2\build.ps1
```

Les scripts construisent `sylvarg/ros2-desktop-vnc:jazzy-webots-external`,
`sylvarg/ros2-desktop-vnc:jazzy-webots-tb3` puis
`sylvarg/ros2-desktop-vnc:jazzy-webots-tb3-ned2` depuis les sources du dépôt.
L'option `--no-cache` s'applique aux trois images. Le Dockerfile accepte
`--build-arg BASE_IMAGE=…` pour choisir un autre parent TB3 sans clé privée.

Compose utilise le même tag que le script de build et reprend les montages et
réglages du TB3. Pour lancer la variante avec le fichier d'environnement macOS :

```sh
docker compose --env-file env.macos -f jazzy-webots-tb3-ned2/docker-compose.yaml up -d
```

Sous Windows ou Linux, utiliser `env.windows` ou `env.linux` à la racine du dépôt.
Ouvrir le bureau sur `http://127.0.0.1:6080`. Arrêter l'ancien service s'il
utilise déjà ce port.

## Synchronisation de l’heure

Compose utilise la synchronisation commune à Jazzy Webots. Sur le Wi-Fi du TP,
renseigner `NTP_SERVERS` avec l’adresse communiquée par l’encadrant. À domicile,
laisser cette variable vide pour utiliser les serveurs publics par défaut.
[Synchronisation de l’heure de Jazzy Webots](../jazzy-webots/README.md#time-synchronisation).

## Fournir la clé SSH au démarrage

Déployer la clé publique sur chaque TurtleBot3 dans `~/.ssh/authorized_keys`
du compte utilisé sur le robot. Dans le fichier d'environnement passé à
`--env-file`, renseigner le **chemin absolu sur l'hôte** vers la clé privée
correspondante :

```dotenv
SSH_KEY_PATH=/chemin/vers/jazzy-webots-tb3/ssh/id_ed25519_tb3_tp
```

Utiliser la même commande Compose que ci-dessus. La clé privée est montée en
lecture seule et copiée dans `~/.ssh/id_rsa_tb3` avec les droits `600` au
démarrage. Pour la simulation, laisser `SSH_KEY_PATH` vide. Voir la
[configuration SSH du TB3](../jazzy-webots-tb3/README.md#optional-ssh-key-for-the-labs)
pour les détails.

## Démarrer Webots sur l’hôte

Depuis la racine du dépôt, lancer le [serveur Webots commun](../local_webots_server/README.md)
dans un terminal de l’hôte. Utiliser le même fichier d’environnement que pour Compose.

```sh
sh local_webots_server/run_webots_host.sh --env-file env.macos
```

Sous Linux, remplacer `env.macos` par `env.linux`. Sous Windows PowerShell :

```powershell
.\local_webots_server\run_webots_host.cmd --env-file env.windows
```

## Connecter les robots

L'image applique le correctif d'arrêt de MoveIt proposé dans la PR #3828
et conserve les capacités de `move_group` chargées jusqu'à la fin du processus.
Le correctif compilé cible MoveIt 2.12.4 et la construction vérifie cette version.

Dans le conteneur, ouvrir `~/.bashrc` avec `eb`, renseigner `TB3_IP` et
`NED2_IP` avec les adresses des robots attribués, puis recharger avec `sb`.
`NED2_IP` est vide par défaut et peut le rester en simulation. Si un `.bashrc`
existant ne contient pas la variable, ajouter la ligne `export NED2_IP="…"`
avec l'adresse attribuée. Si le fichier provient d'une ancienne image TB3,
renommer la ligne `export ROBOT_IP=…` en `export TB3_IP=…` pour conserver
l'adresse du poste.
Le lancement `turtlebot3_bridge` se connecte au TB3 attribué et garde les
interfaces Ned2 et l'horloge de simulation dans le conteneur. L'alias `zenoh`
reste disponible pour les postes qui l'utilisent déjà.

Monter le workspace du TP qui contient les dossiers `turtlebot3_labs` et
`ned2_labs`, puis compiler les paquets dans le conteneur :

```sh
cd ~/ros2_ws
colcon build --symlink-install --cmake-clean-cache \
  --packages-select turtlebot3_webots turtlebot3_bridge ned2_webots ned2_bridge ned2_moveit
source install/setup.bash
```

Pour connecter le TB3 réel, arrêter sa simulation puis lancer :

```sh
ros2 launch turtlebot3_bridge bridge.launch.py
```

Pour le Ned2, choisir un mode et lancer chaque commande dans son propre
terminal. Attendre que le contrôleur soit prêt avant de lancer MoveIt.

| Mode | Premier terminal | Deuxième terminal |
| --- | --- | --- |
| Simulation, avec le serveur Webots sur l'hôte | `ros2 launch ned2_webots empty_world.launch.py` | `ros2 launch ned2_moveit moveit.launch.py use_sim_time:=true` |
| Robot réel attribué | `ros2 launch ned2_bridge bridge.launch.py` | `ros2 launch ned2_moveit moveit.launch.py use_sim_time:=false` |

Arrêter les deux lancements Ned2 avant de changer de mode. MoveIt expose
l'action ROS 2 `/ned2/move_action` dans les deux cas. Le bridge Niryo
accède au Ned2 réel via son port TCP 9090. Se reporter à
`ned2_labs/INSTALLATION_TP.md` dans le workspace pour l'attribution des
robots et la recette sur le Wi-Fi.
