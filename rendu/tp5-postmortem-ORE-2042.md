# Post-mortem ORE-2042 : split-brain

J'ai fait injecter cette panne sur mon lab par Claude, comme exercice. Claude a retiré la panne et m'a aidé à rédiger ce document. Les personnes ne sont pas en cause : je cherche ce qui a rendu la panne possible.

## 1. Résumé
Le 18/12/2026 à 09:33, une règle de pare-feu a bloqué le port 5405 (Corosync) sur n1 et n2. Les deux noeuds ont perdu le contact et ont porté la VIP en même temps. La règle a été retirée à 10:09:47 et le cluster s'est reformé à 10:09:50.

## 2. Impact
- Durée : 36 minutes (09:33:28 à 10:09:50).
- Périmètre : n1 et n2, donc tout le service OréadeTrack.
- Vu du client : le site répondait, mais deux machines répondaient pour la même adresse. Les clients pouvaient tomber sur l'une ou l'autre.

## 3. Chronologie

| Heure | Événement | Source |
|---|---|---|
| 09:33:28 | n1 et n2 perdent le lien Corosync (`link: 0 is down`) | journalctl corosync, n1 et n2 |
| 09:33:33 | chaque noeud forme un cluster seul (`Members left`) | journalctl corosync, n1 et n2 |
| 09:33:40 | alerte « Cluster dégradé » | alerts.log |
| 09:33:43 | alerte « Bascule de la VIP » | alerts.log |
| 09:34:13 | alerte « Split-brain suspecté » | alerts.log |
| 09:58:34 | relevé : VIP sur n1 et n2, deux adresses MAC, port 5405 bloqué | sortie `095751-entrainement-constat.txt` |
| 10:09:47 | règle de pare-feu retirée sur n1, puis n2 | sortie de la commande `nft` |
| 10:09:49 | le lien remonte (`link: 0 is up`) | journalctl corosync, n1 |
| 10:09:50 | n1 et n2 reforment un seul cluster (`Members joined`) | journalctl corosync, n1 |
| 10:10:13 | « Split-brain suspecté » résolu | alerts.log |
| 10:15:12 | « Bascule de la VIP » résolue | alerts.log |

## 4. Cause racine

**Cause déclenchante** : le port 5405 est bloqué par le pare-feu sur n1 et n2.

**Cinq pourquoi** :
1. Pourquoi deux noeuds portaient-ils la VIP ? Parce que n1 et n2 ne se parlaient plus.
2. Pourquoi ne se parlaient-ils plus ? Parce que le port 5405 était bloqué.
3. Pourquoi n2 a-t-il pris la VIP alors que n1 l'avait encore ? Il croit que n1 est mort, donc il prend la VIP.
4. Pourquoi rien ne l'en a empêché ? Rien ne vérifie si n1 est vraiment mort : `stonith-enabled: false` et `no-quorum-policy: ignore` dans `pcs property config`, et pas d'arbitre.

**Cause racine** : dans mon cluster, rien ne vérifie si n1 est vraiment mort. Le pare-feu n'est que la cause déclenchante : une autre coupure du réseau entre n1 et n2 donnerait le même résultat.

## 5. Détection
Ma supervision Zabbix a vu le problème toute seule : « Cluster dégradé » 12 secondes après le début, « Split-brain suspecté » après 45 secondes.

## 6. Ce qui a bien ou mal fonctionné
- Bien : les alertes sont parties en moins d'une minute, et le relevé a montré les deux adresses MAC et le pare-feu.
- Mal : j'ai mis 24 minutes entre l'alerte et le premier relevé, et 36 minutes avant la réparation.

## 7. Actions correctives

| Action | Responsable | Échéance |
|---|---|---|
| Activer le fencing (STONITH) : éteindre l'autre noeud avant de prendre sa place | David Tang | 08/01/2027 |
| Ajouter un arbitre (qdevice) sur adm | David Tang | 08/01/2027 |
| Gérer le pare-feu avec Ansible, port 5405 ouvert entre n1 et n2 | David Tang | 15/01/2027 |
| Non technique : prévenir l'équipe avant de toucher au pare-feu | David Tang | 21/12/2026 |

## 8. Leçons
J'ai appris que quand un noeud n'entend plus l'autre, ça ne veut pas dire qu'il est mort, donc il faut vérifier avant de prendre la VIP.
