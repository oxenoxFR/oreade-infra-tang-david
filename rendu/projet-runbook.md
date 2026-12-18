# Runbook d'astreinte OréadeTrack

Lab : adm = 192.168.56.10 (Zabbix), n1 = 192.168.56.11, n2 = 192.168.56.12, VIP (adresse du site) = 192.168.56.100.

## Alerte : VIP indisponible — sévérité Disaster

**Ce que ça veut dire** : A COMPLETER

**Impact client probable** : service coupé. Le client a une erreur, plus de site.

**Premières vérifications** (résultat attendu si tout va bien) :

1. `curl -s -m 5 http://192.168.56.100/health` depuis adm : répond `ok`
2. `sudo pcs status` sur n1 : n1 et n2 `Online`, `oreade_vip` et `oreade_nginx` `Started` sur le même noeud
3. `ip -4 addr show enp0s8` sur n1 et sur n2 : l'adresse 192.168.56.100 est sur un seul des deux

**Actions autorisées** sans escalade : A COMPLETER

**À ne surtout pas faire** : A COMPLETER

**Escalade** : David Tang, au bout de 5 minutes.

## Alerte : Split-brain suspecté — sévérité Disaster

**Ce que ça veut dire** : A COMPLETER

**Impact client probable** : données incohérentes. Le client voit des pages différentes.

**Premières vérifications** (résultat attendu si tout va bien) :

1. `ip -4 addr show enp0s8` sur n1 et sur n2 : l'adresse 192.168.56.100 est sur un seul des deux
2. `sudo corosync-cfgtool -s` sur n1 et sur n2 : l'autre noeud est `connected`
3. `sudo pcs status` sur n1 : n1 et n2 `Online`, `oreade_vip` et `oreade_nginx` `Started` sur le même noeud

**Actions autorisées** sans escalade : A COMPLETER

**À ne surtout pas faire** : A COMPLETER

**Escalade** : David Tang, au bout de 5 minutes.

## Alerte : Cluster dégradé — sévérité High

**Ce que ça veut dire** : A COMPLETER

**Impact client probable** : aucun. Le site marche sur l'autre noeud.

**Premières vérifications** (résultat attendu si tout va bien) :

1. `curl -s -m 5 http://192.168.56.100/health` depuis adm : répond `ok`
2. `sudo pcs status` sur n1 : n1 et n2 `Online`, `oreade_vip` et `oreade_nginx` `Started` sur le même noeud
3. `sudo corosync-quorumtool -s` sur n1 : `Quorate: Yes` et `Total votes: 2`

**Actions autorisées** sans escalade : A COMPLETER

**À ne surtout pas faire** : A COMPLETER

**Escalade** : A COMPLETER

## Alerte : Bascule de la VIP — sévérité Warning

**Ce que ça veut dire** : A COMPLETER

**Impact client probable** : dégradé. Une petite coupure de quelques secondes.

**Premières vérifications** (résultat attendu si tout va bien) :

1. `curl -s -m 5 http://192.168.56.100/health` depuis adm : répond `ok`
2. `ip -4 addr show enp0s8` sur n1 et sur n2 : l'adresse 192.168.56.100 est sur un seul des deux
3. `sudo pcs status` sur n1 : n1 et n2 `Online`, `oreade_vip` et `oreade_nginx` `Started` sur le même noeud

**Actions autorisées** sans escalade : A COMPLETER

**À ne surtout pas faire** : A COMPLETER

**Escalade** : A COMPLETER

