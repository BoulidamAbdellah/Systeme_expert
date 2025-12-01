/* ============================================================
   TP5 – Système Expert Médical Simplifié
   ENSA Khouribga – Université Sultan Moulay Slimane
   Ingénierie des Connaissances – 2025/2026
   ------------------------------------------------------------
   Contenu du fichier : Base de connaissances + Interaction
   ============================================================ */

:- dynamic reponse/2.

/* ------------------------------------------------------------
   PARTIE 1 : Symptômes utilisés (référentiel)
   ------------------------------------------------------------ */

symptome(fievre).
symptome(toux).
symptome(mal_gorge).
symptome(fatigue).
symptome(courbatures).
symptome(mal_tete).
symptome(eternuements).
symptome(nez_qui_coule).

/* ------------------------------------------------------------
   PARTIE 2 : QUESTIONS À L’UTILISATEUR
   ------------------------------------------------------------ */

% pose_question(Symptome, Reponse)
pose_question(S, o) :-
    format("Avez-vous ~w ? (o/n) : ", [S]),
    read(R), R == o.

pose_question(S, n) :-
    format("Avez-vous ~w ? (o/n) : ", [S]),
    read(R), R == n.

% a_symptome(S) = vrai si l'utilisateur possède le symptôme S
a_symptome(S) :-
    reponse(S, o), !.

a_symptome(S) :-
    reponse(S, n), !, fail.

a_symptome(S) :-
    pose_question(S, R),
    assert(reponse(S, R)),
    R == o.

/* ------------------------------------------------------------
   PARTIE 3 : DÉFINITION DES MALADIES (règles dynamiques)
   ------------------------------------------------------------ */

maladie_dyn(grippe) :-
    a_symptome(fievre),
    a_symptome(courbatures),
    a_symptome(fatigue).

maladie_dyn(angine) :-
    a_symptome(mal_gorge),
    a_symptome(fievre).

maladie_dyn(covid) :-
    a_symptome(fievre),
    a_symptome(toux),
    a_symptome(fatigue).

maladie_dyn(allergie) :-
    a_symptome(eternuements),
    a_symptome(nez_qui_coule),
    \+ a_symptome(fievre).

/* ------------------------------------------------------------
   PARTIE 4 : SYMPTÔMES CARACTÉRISTIQUES POUR L’EXPLICATION
   ------------------------------------------------------------ */

symptomes_maladie(grippe,      [fievre, courbatures, fatigue]).
symptomes_maladie(angine,      [mal_gorge, fievre]).
symptomes_maladie(covid,       [fievre, toux, fatigue]).
symptomes_maladie(allergie,    [eternuements, nez_qui_coule]).

/* ------------------------------------------------------------
   PARTIE 5 : RAISONNEMENT
   ------------------------------------------------------------ */

% Retourne toutes les maladies compatibles avec les réponses de l’utilisateur
trouver_maladies(Liste) :-
    findall(M, maladie_dyn(M), Liste).

/* ------------------------------------------------------------
   PARTIE 6 : AFFICHAGE DES RÉSULTATS
   ------------------------------------------------------------ */

afficher_resultats([]) :-
    writeln("Aucune maladie détectée. Consultez un médecin si nécessaire."), !.

afficher_resultats([M|R]) :-
    format("Possible maladie : ~w~n", [M]),
    expliquer(M),
    afficher_resultats(R).

/* ------------------------------------------------------------
   PARTIE 7 : EXPLICATION ("POURQUOI ?")
   ------------------------------------------------------------ */

expliquer(Maladie) :-
    symptomes_maladie(Maladie, Liste),
    include(a_symptome, Liste, Confirmes),
    format(" → Car vous présentez : ~w~n", [Confirmes]).

/* ------------------------------------------------------------
   PARTIE 8 : POINT D’ENTRÉE DU SYSTÈME EXPERT
   ------------------------------------------------------------ */

expert :-
    writeln("===== SYSTEME EXPERT MEDICAL (TP5 ENSA KHOURIBGA) ====="),
    retractall(reponse(_, _)),     % effacer les anciennes réponses
    trouver_maladies(Liste),
    writeln("===== RESULTATS ====="),
    afficher_resultats(Liste),
    writeln("=====================================").
