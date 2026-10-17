# ==============================================================================
# Configuration de l'UMASK global - Niveau RENFORCÉ (ANSSI BP-028 v2.0)
# ==============================================================================
# Ce script de profil définit le masque de création de fichiers (UMASK) par défaut
# pour l'ensemble des sessions interactives des utilisateurs du système.
# ==============================================================================

# R36 - Modifier la valeur par défaut de UMASK pour les sessions utilisateur
# Positionner l'UMASK à 0077 garantit que tout fichier ou répertoire créé par
# un utilisateur interactif ne sera accessible en lecture et en écriture QUE par
# son propriétaire légitime (droits 0600 pour les fichiers, 0700 pour les répertoires).
# Le reste du monde et les membres du groupe de l'utilisateur n'ont aucun accès.
umask 0077
