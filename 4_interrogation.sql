-- Projections et sélections, avec tri, données uniques et utilisation de masques, IN, BETWEEN 

-- 1. Biens à Paris avec prix de vente entre 400000 et 900000, triés par prix décroissant
SELECT *
FROM Bien
WHERE ADRESSE_BIEN LIKE '%Paris%'
  AND PRIX_VENTE BETWEEN 400000 AND 900000
ORDER BY PRIX_VENTE DESC;

-- 2. Clients ayant un budget > 800000
SELECT *
FROM Client
WHERE BUDGET_MAX > 800000
ORDER BY BUDGET_MAX DESC;

-- 3. Types de biens distincts gérés par l’agence
SELECT DISTINCT TYPE_BIEN
FROM Bien
ORDER BY TYPE_BIEN;

-- 4. Visites réalisées après le 1er février 2025
SELECT *
FROM Visite
WHERE DATE_VISITE >= '2025-02-01'
ORDER BY DATE_VISITE;

-- 5. Paiements dont le montant est dans une certaine liste
SELECT *
FROM Paiement
WHERE MONTANT IN (1400, 2100, 3200)
ORDER BY DATE_PAIE;

-- -------------------------------------------------------------------
-- Fonctions d’agrégation permettant de calculer des statistiques, utilisées avec GROUP BY et HAVING

-- 6. Prix de vente moyen par TYPE_BIEN
SELECT TYPE_BIEN, AVG(PRIX_VENTE) AS prix_moyen
FROM Bien
WHERE PRIX_VENTE IS NOT NULL
GROUP BY TYPE_BIEN;

-- 7. Nombre de biens par type, en ne gardant que ceux qui en ont au moins 3
SELECT TYPE_BIEN, COUNT(*) AS nb_biens
FROM Bien
GROUP BY TYPE_BIEN
HAVING COUNT(*) >= 3;

-- 8. Nombre de visites par bien
SELECT ID_BIEN, COUNT(*) AS nb_visites
FROM Visite
GROUP BY ID_BIEN
ORDER BY nb_visites DESC;

-- 9. Montant total payé par contrat
SELECT ID_CONTRAT, SUM(MONTANT) AS total_paye
FROM Paye
JOIN Paiement USING(ID_PAIEMENT)
GROUP BY ID_CONTRAT;

-- 10. Honoraires moyens par type de mandat
SELECT TYPE_MANDAT, AVG(CAST(HONORAIRES AS DECIMAL(15,2))) AS honoraires_moyens
FROM Mandat
GROUP BY TYPE_MANDAT;

-- -------------------------------------------------------------------
-- Jointures internes, externes, simples, multiples

-- 11. Liste des contrats avec le client et l’adresse du bien
SELECT *
FROM Contrat
JOIN Client USING(ID_CLIENT)
JOIN Bien USING(ID_BIEN);

-- 12. Visites avec nom de l’agent organisateur
SELECT *
FROM Visite
JOIN Bien USING(ID_BIEN)
JOIN Organise USING(ID_VISITE)
JOIN Agent USING(ID_AGENT);

-- 13. Biens avec leur propriétaire
SELECT ID_BIEN, ADRESSE_BIEN, NOM_PROP, PRENOM_PROP
FROM Bien
JOIN Propriétaire USING(ID_PROP);

-- 14. Mandats avec bien et propriétaire
SELECT ID_MANDAT, TYPE_MANDAT, DATE_DEBUT, DATE_FIN, ADRESSE_BIEN, NOM_PROP
FROM Mandat
JOIN Bien USING(ID_BIEN)
JOIN Propriétaire USING(ID_PROP);

-- 15. Nombre de visites par agent (via Organise)
SELECT ID_AGENT, NOM_AGENT, COUNT(ID_VISITE) AS nb_visites
FROM Agent
JOIN Organise USING(ID_AGENT)
JOIN Visite USING(ID_VISITE)
GROUP BY ID_AGENT, NOM_AGENT;

-- -------------------------------------------------------------------
-- Requêtes imbriquées avec (NOT) IN, (NOT) EXISTS, ANY, ALL

-- 16. Biens qui ont au moins une visite 
SELECT ID_BIEN, ADRESSE_BIEN
FROM Bien
WHERE ID_BIEN IN (
  SELECT DISTINCT ID_BIEN FROM Visite
);

-- 17. Clients qui ont signé au moins un contrat
SELECT ID_CLIENT, NOM_CLIENT, PRENOM_CLIENT
FROM Client
WHERE EXISTS (
  SELECT 1
  FROM Contrat
  WHERE Contrat.ID_CLIENT = Client.ID_CLIENT
);

-- 18. Biens qui ont au moins un mandat
SELECT ID_BIEN, ADRESSE_BIEN
FROM Bien
WHERE EXISTS (
  SELECT 1
  FROM Mandat
  WHERE Mandat.ID_BIEN = Bien.ID_BIEN
);

-- 19. Clients dont le budget est supérieur à tous les prix de biens à Lyon
SELECT ID_CLIENT, NOM_CLIENT, PRENOM_CLIENT, BUDGET_MAX
FROM Client
WHERE BUDGET_MAX > ALL (
  SELECT PRIX_VENTE
  FROM Bien
  WHERE ADRESSE_BIEN LIKE '%Lyon%'
    AND PRIX_VENTE IS NOT NULL
);

-- 20. Clients qui ont signé plusieurs contrats
SELECT ID_CLIENT, NOM_CLIENT, PRENOM_CLIENT
FROM Client
WHERE 2 <= (
  SELECT COUNT(*)
  FROM Contrat
  WHERE Contrat.ID_CLIENT = Client.ID_CLIENT
);
