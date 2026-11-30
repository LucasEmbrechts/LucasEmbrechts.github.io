/*
	UAA7 – SQL Extraction – Exercices supplémentaires
	Requêtes du corrigé (base boutique_jeux.sql)
*/

SELECT nom, prix
FROM JEU
WHERE categorie = 'AMB' OR categorie = 'COO' AND prix > 30;

SELECT nom, prenom
FROM CLIENT
WHERE email = NULL;

SELECT DISTINCT ville
FROM CLIENT
WHERE dateInscription < '2026-01-01'
ORDER BY ville;

SELECT nom, stock
FROM JEU
WHERE stock BETWEEN 0 AND 4
ORDER BY stock DESC, nom;

SELECT nom
FROM CLIENT
WHERE nom LIKE '_e%';

SELECT nom, prix * 2 AS prixDouble
FROM JEU
WHERE note IS NULL;

SELECT num, ville
FROM CLIENT
WHERE ville NOT IN ('Namur', 'Ciney') AND parrain IS NOT NULL;

SELECT COUNT(*), COUNT(note), MAX(note)
FROM JEU;

SELECT ville, COUNT(*)
FROM CLIENT
GROUP BY ville
HAVING COUNT(*) >= 2;

SELECT j.nom, c.libelle
FROM JEU j
JOIN CATEGORIE c ON j.categorie = c.code
WHERE j.stock = 0;

SELECT c.nom, c.prenom
FROM CLIENT c
LEFT JOIN COMMANDE co ON co.client = c.num
WHERE co.num IS NULL;

SELECT f.nom, f.prenom, p.nom AS parrain
FROM CLIENT f
JOIN CLIENT p ON f.parrain = p.num;

SELECT commande, SUM(quantite * prixUnitaire) AS montant
FROM LIGNE
GROUP BY commande
ORDER BY montant DESC;

SELECT categorie, MIN(prix), MAX(prix)
FROM JEU
WHERE ageMin <= 8
GROUP BY categorie;

SELECT client, COUNT(*)
FROM COMMANDE
WHERE statut = 'livrée'
GROUP BY client
HAVING COUNT(*) > 1
ORDER BY client;

SELECT j.nom, c.libelle, j.prix
FROM JEU j
JOIN CATEGORIE c ON j.categorie = c.code
WHERE c.libelle IN ('Stratégie', 'Coopératif')
ORDER BY j.prix DESC;

SELECT nom FROM JEU WHERE nom LIKE '%an%';

SELECT nom, prenom FROM CLIENT WHERE email IS NULL;

SELECT categorie, COUNT(*) FROM JEU GROUP BY categorie HAVING COUNT(*) >= 3;

SELECT c.libelle, j.nom FROM CATEGORIE c LEFT JOIN JEU j ON j.categorie = c.code;

SELECT COUNT(DISTINCT ville) FROM CLIENT;

SELECT num, dateCom FROM COMMANDE WHERE dateCom BETWEEN '2025-01-01' AND '2025-12-31';

SELECT nom, prix FROM JEU ORDER BY prix DESC, nom;

SELECT AVG(prix) AS prixMoyen FROM JEU WHERE categorie = 'STR';

SELECT nom FROM CLIENT WHERE email IS NULL;

SELECT nom FROM JEU WHERE nom LIKE 'Le%';

SELECT nom, prix FROM JEU
WHERE (categorie = 'AMB' OR categorie = 'FAM') AND prix < 20;

SELECT categorie, COUNT(*) FROM JEU
GROUP BY categorie
HAVING COUNT(*) > 2;

SELECT c.nom, co.client, COUNT(*)
FROM COMMANDE co
JOIN CLIENT c ON co.client = c.num
GROUP BY co.client, c.nom;

SELECT co.num, co.dateCom, c.nom
FROM COMMANDE co
JOIN CLIENT c ON co.client = c.num;

SELECT c.nom, c.prenom, COUNT(co.num)
FROM CLIENT c
LEFT JOIN COMMANDE co ON co.client = c.num
GROUP BY c.num, c.nom, c.prenom;

SELECT nom, prix * 1.21 AS prixTVA FROM JEU
WHERE prix * 1.21 > 30;

SELECT nom FROM CLIENT
WHERE ville IN ('Namur', 'Dinant');

SELECT nom FROM CLIENT
WHERE ville = 'Namur' OR ville = 'Dinant';

SELECT nom FROM JEU
WHERE prix BETWEEN 22 AND 34.90;

SELECT nom FROM JEU
WHERE prix > 22 AND prix < 34.90;

SELECT COUNT(*) FROM CLIENT;

SELECT COUNT(email) FROM CLIENT;

SELECT DISTINCT ville FROM CLIENT;

SELECT ville FROM CLIENT
GROUP BY ville;

SELECT nom FROM JEU
WHERE note >= 8 OR note < 8;

SELECT nom FROM JEU;

SELECT c.nom, co.num
FROM CLIENT c
LEFT JOIN COMMANDE co ON co.client = c.num
WHERE co.statut = 'livrée';

SELECT c.nom, co.num
FROM CLIENT c
JOIN COMMANDE co ON co.client = c.num
WHERE co.statut = 'livrée';

SELECT categorie, COUNT(*) FROM JEU
WHERE categorie != 'AMB'
GROUP BY categorie;

SELECT categorie, COUNT(*) FROM JEU
GROUP BY categorie
HAVING categorie != 'AMB';

SELECT j.nom, c.libelle
FROM JEU j
JOIN CATEGORIE c ON j.categorie = c.code;

SELECT j.nom, c.libelle
FROM JEU j
LEFT JOIN CATEGORIE c ON j.categorie = c.code;

SELECT c.libelle, j.nom
FROM CATEGORIE c
LEFT JOIN JEU j ON j.categorie = c.code;

SELECT j.nom, c.libelle
FROM JEU j
FULL OUTER JOIN CATEGORIE c ON j.categorie = c.code;

SELECT f.nom, f.prenom, p.nom AS parrain
FROM CLIENT f
LEFT JOIN CLIENT p ON f.parrain = p.num;

SELECT j.nom, co.dateCom, c.nom
FROM LIGNE l
JOIN JEU j ON l.jeu = j.id
JOIN COMMANDE co ON l.commande = co.num
JOIN CLIENT c ON co.client = c.num;

SELECT num, client
FROM COMMANDE
WHERE statut = 'livrée';

SELECT co.num, co.client, l.jeu, l.quantite, l.prixUnitaire
FROM COMMANDE co
JOIN LIGNE l ON l.commande = co.num
WHERE co.statut = 'livrée';

SELECT c.nom, c.prenom, c.ville, l.quantite, l.prixUnitaire
FROM COMMANDE co
JOIN LIGNE l ON l.commande = co.num
JOIN CLIENT c ON co.client = c.num
WHERE co.statut = 'livrée' AND c.ville IN ('Namur', 'Ciney');

SELECT c.nom, c.prenom, SUM(l.quantite) AS nbJeux,
       SUM(l.quantite * l.prixUnitaire) AS montant
FROM COMMANDE co
JOIN LIGNE l ON l.commande = co.num
JOIN CLIENT c ON co.client = c.num
WHERE co.statut = 'livrée' AND c.ville IN ('Namur', 'Ciney')
GROUP BY c.num, c.nom, c.prenom;

SELECT c.nom, c.prenom, SUM(l.quantite) AS nbJeux,
       SUM(l.quantite * l.prixUnitaire) AS montant
FROM COMMANDE co
JOIN LIGNE l ON l.commande = co.num
JOIN CLIENT c ON co.client = c.num
WHERE co.statut = 'livrée' AND c.ville IN ('Namur', 'Ciney')
GROUP BY c.num, c.nom, c.prenom
HAVING SUM(l.quantite * l.prixUnitaire) > 50
ORDER BY montant DESC;

SELECT j.nom, j.stock, SUM(l.quantite) AS vendus
FROM JEU j
JOIN LIGNE l ON l.jeu = j.id
JOIN COMMANDE co ON l.commande = co.num
WHERE co.statut != 'annulée' AND j.stock < 10
GROUP BY j.id, j.nom, j.stock
HAVING SUM(l.quantite) >= 2
ORDER BY j.stock;

SELECT c.nom, c.prenom, c.email, COUNT(*) AS nbCommandes
FROM CLIENT c
JOIN COMMANDE co ON co.client = c.num
WHERE co.statut = 'livrée' AND c.email IS NOT NULL
GROUP BY c.num, c.nom, c.prenom, c.email
HAVING COUNT(*) >= 2
ORDER BY nbCommandes DESC, c.nom;

SELECT ca.libelle, SUM(l.quantite * l.prixUnitaire) AS chiffreAffaires
FROM CATEGORIE ca
JOIN JEU j ON j.categorie = ca.code
JOIN LIGNE l ON l.jeu = j.id
JOIN COMMANDE co ON l.commande = co.num
WHERE co.statut = 'livrée'
  AND co.dateCom BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY ca.code, ca.libelle
HAVING SUM(l.quantite * l.prixUnitaire) > 60
ORDER BY chiffreAffaires DESC;

