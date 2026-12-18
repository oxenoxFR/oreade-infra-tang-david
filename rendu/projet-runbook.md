# Runbook d'astreinte OréadeTrack

Lab : adm = 192.168.56.10 (Zabbix), n1 = 192.168.56.11, n2 = 192.168.56.12, VIP (adresse du site) = 192.168.56.100.

## Alerte : VIP indisponible — sévérité Disaster

**Ce que ça veut dire** : l'adresse du site ne répond plus.

**Impact client probable** : service coupé. Le client a une erreur, plus de site.

**Premières vérifications** (résultat attendu si tout va bien) :

1. `curl -s -m 5 http://192.168.56.100/health` depuis adm : répond `ok`
2. `sudo pcs status` sur n1 : n1 et n2 `Online`, `oreade_vip` et `oreade_nginx` `Started` sur le même noeud
3. `ip -4 addr show enp0s8` sur n1 et sur n2 : l'adresse 192.168.56.100 est sur un seul des deux
4. `sudo nft -a list ruleset` sur le noeud qui a la VIP : aucune règle ne bloque le port 80 (ajouté après ORE-2041)

**Actions autorisées** sans escalade : si `pcs status` affiche `Stopped (disabled)`, vérifier qui l'a arrêté et pourquoi, puis relancer : `sudo pcs resource enable oreade_web` sur n1.

**À ne surtout pas faire** : redémarrer les VM « pour voir » : on ne sait plus d'où ça vient et ça peut revenir.

**Escalade** : David Tang, au bout de 5 minutes.

## Alerte : Split-brain suspecté — sévérité Disaster

**Ce que ça veut dire** : aucun noeud ne porte l'adresse du site, ou les deux la portent.

**Impact client probable** : données incohérentes. Le client voit des pages différentes.

**Premières vérifications** (résultat attendu si tout va bien) :

1. `ip -4 addr show enp0s8` sur n1 et sur n2 : l'adresse 192.168.56.100 est sur un seul des deux
2. `sudo corosync-cfgtool -s` sur n1 et sur n2 : l'autre noeud est `connected`
3. `sudo pcs status` sur n1 : n1 et n2 `Online`, `oreade_vip` et `oreade_nginx` `Started` sur le même noeud
4. `sudo nft -a list ruleset` sur n1 et sur n2 : aucune règle ne bloque le port 5405, celui de Corosync (ajouté après ORE-2042)

**Actions autorisées** sans escalade : regarder et noter ce que voient n1, n2 et adm, sans rien modifier.

**À ne surtout pas faire** : forcer le service sur les deux noeuds : les clients tombent sur l'un ou l'autre, au hasard. Ne pas redémarrer les VM non plus, on ne sait plus d'où ça vient.

**Escalade** : David Tang, au bout de 5 minutes.

## Alerte : Cluster dégradé — sévérité High

**Ce que ça veut dire** : il ne reste qu'un noeud, donc plus de secours.

**Impact client probable** : aucun. Le site marche sur l'autre noeud.

**Premières vérifications** (résultat attendu si tout va bien) :

1. `curl -s -m 5 http://192.168.56.100/health` depuis adm : répond `ok`
2. `sudo pcs status` sur n1 : n1 et n2 `Online`, `oreade_vip` et `oreade_nginx` `Started` sur le même noeud
3. `sudo corosync-quorumtool -s` sur n1 : `Quorate: Yes` et `Total votes: 2`

**Actions autorisées** sans escalade : vérifier que le site répond, et noter l'heure et le noeud perdu.

**À ne surtout pas faire** : redémarrer le noeud qui reste : le site est coupé, il n'y a plus personne pour prendre le relais.

**Escalade** : David Tang, le matin, tant que le site fonctionne. Si le site ne répond plus, suivre la fiche « VIP indisponible ».

## Alerte : Bascule de la VIP — sévérité Warning

**Ce que ça veut dire** : le site a changé de noeud.

**Impact client probable** : dégradé. Une petite coupure de quelques secondes.

**Premières vérifications** (résultat attendu si tout va bien) :

1. `curl -s -m 5 http://192.168.56.100/health` depuis adm : répond `ok`
2. `ip -4 addr show enp0s8` sur n1 et sur n2 : l'adresse 192.168.56.100 est sur un seul des deux
3. `sudo pcs status` sur n1 : n1 et n2 `Online`, `oreade_vip` et `oreade_nginx` `Started` sur le même noeud
4. `ansible-playbook site.yml --check --diff` sur adm, compte oreade, dans `~/oreade-infra` : `changed=0` sur n1 et n2, donc les deux noeuds servent la même version (ajouté après ORE-2043)

**Actions autorisées** sans escalade : vérifier que le site répond et noter l'heure.

**À ne surtout pas faire** : remettre tout de suite le site sur n1 : il faut d'abord chercher pourquoi n1 a planté.

**Escalade** : David Tang, le matin, tant que le site fonctionne. Si le site ne répond plus, suivre la fiche « VIP indisponible ».

