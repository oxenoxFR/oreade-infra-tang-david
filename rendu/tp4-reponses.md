# TP4 - Réponses

## 1. Les deux situations que détecte le déclencheur « Split-brain suspecté »

Le déclencheur sonne dans deux cas : quand aucun noeud ne porte la VIP, et quand les deux noeuds la portent en même temps. Le deuxième cas est grave pour le client parce que le client voit des pages différentes.

## 2. Différence entre `enabled` de l'agent et `enabled` de nginx

L'agent est enabled parce qu'il surveille les deux noeuds. nginx n'est pas enabled parce que Pacemaker décide. Si nginx démarrait tout seul sur les deux noeuds, le cluster ne contrôle plus.
