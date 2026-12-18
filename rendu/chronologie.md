# Chronologie en direct, vendredi 18 décembre 2026

- 09:58:25 : entraînement : début de la panne
- 12:04:47 : ORE-2041 : panne injectée sur le lab (cause non donnée à David)
- 12:06:31 : ORE-2041 : cause trouvée (port 80 bloqué sur n1), fiche étapes 1 à 5 écrites
- 12:06:31 : ORE-2041 : correction, suppression de la règle (handle 2)
- 12:06:43 : ORE-2043 : panne injectée sur le lab (cause non donnée à David)
- 12:06:53 : ORE-2043 : service déplacé sur n2 pour comparer les deux noeuds
- 12:07:45 : ORE-2043 : cause trouvée (n2 différent du code Ansible), fiche étapes 1 à 5 écrites
- 12:07:46 : ORE-2043 : correction, ansible-playbook site.yml
- 12:08:19 : ORE-2043 : vérifié sur n2 puis n1, service revenu sur n1
