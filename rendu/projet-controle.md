# Contrôle : Bascule de la VIP

## 1. La question d'exploitation

« Saurez-vous qu'une bascule a eu lieu cette nuit ? »

Après une bascule le site marche encore, mais si l'autre noeud plante aussi, le site est capoute.

## 2. L'item et le déclencheur

| | |
|---|---|
| Hôtes | n1 et n2 |
| Clé | `cluster.vip.local` (1 si le noeud porte la VIP, sinon 0) |
| Type / intervalle | Zabbix agent / 30 s |
| Déclencheur | `Bascule de la VIP` |
| Expression | `max(/n1/cluster.vip.local,5m)=1 and max(/n2/cluster.vip.local,5m)=1` |
| Sévérité | Warning |

L'expression est vraie quand les deux noeuds ont porté la VIP dans les 5 dernières minutes.

Justification de la sévérité : pas besoin de réveiller le collègue, il est 3h du mat. Tant que ça fonctionne, il pourra le faire demain.

## 3. La preuve

Test du 18/12/2026 : `pcs resource move oreade_web n2`, puis retour avec `pcs resource move oreade_web n1`.

| Heure | Événement |
|---|---|
| 00:50:56 | déplacement vers n2 |
| 00:51:13 | PROBLEM: Bascule de la VIP |
| 00:51:40 | retour sur n1 |
| 00:56:13 | RESOLVED: Bascule de la VIP |

Extrait de `alerts.log` (complet dans `projet-controle-alerts.log`) :

```
2026-12-18 00:51:13 | astreinte | PROBLEM: Bascule de la VIP | severite=Warning hote=n1 debut=2026.12.18 00:51:13
2026-12-18 00:56:13 | astreinte | RESOLVED: Bascule de la VIP | hote=n1 duree=5m 0s fin=2026.12.18 00:56:13
```

Captures : `captures/08-declencheurs-corriges.png` et `captures/09-controle-bascule-history.png`. La capture `07-controle-bascule-detectee.png` vient d'un premier test, à 00:45.

## 4. Le risque de faux positif

Si je dois mettre à jour n1, je mets le site sur n2 et l'alerte va sonner pour rien.

J'ai vu un défaut au premier test, corrigé avec l'aide de Claude : mon expression demandait aussi qu'un seul noeud porte la VIP au moment de la mesure. Comme Zabbix lit n1 et n2 à une seconde d'écart, l'alerte s'est fermée puis rouverte pendant le retour sur n1. J'ai fait retirer cette condition, et au deuxième test il n'y a eu qu'une seule alerte.

Pour limiter ça, je déclare une maintenance sur n1 et n2 dans Zabbix avant de déplacer le site. Je ne la laisse pas active toute la semaine, sinon on rate les vraies alertes.
