SET search_path TO "Centaures";
-- ===== Jeu de données valide =====

INSERT INTO Type_adresse VALUES ('DOM','domicile'),('TRAV','travail'),('COUR','courriel principal');

INSERT INTO Client VALUES (1,'Chiron','Kentauros','chiron@olympe.gr','+30 210 555 0101');

INSERT INTO Adresse (no_client,code_type,nature) VALUES (1,'DOM','P'),(1,'TRAV','P'),(1,'COUR','V');

INSERT INTO Adresse_physique (no_client,code_type,rue,ville,code_postal,pays) VALUES
  (1,'DOM','12 rue de l''Olympe','Athènes','10552','Grèce'),(1,'TRAV','3 route du Pélion','Volos','38221','Grèce');

INSERT INTO Adresse_virtuelle (no_client,code_type,courriel_livraison) VALUES (1,'COUR','chiron@olympe.gr');

INSERT INTO Produit VALUES (12,'Lampe à huile','Lampe en terre cuite',25.00,'P'),(30,'Carte d''Asie Mineure','Carte numérique',9.99,'V');

INSERT INTO Produit_physique (no_produit,poids,volume) VALUES (12,0.8,1.5);

INSERT INTO Produit_virtuel (no_produit,url_distribution) VALUES (30,'https://centaures.gr/dl/30');

INSERT INTO Entrepot VALUES (1,'Entrepôt de Delphes','Route sacrée, Delphes');

INSERT INTO Stocker VALUES (12,1,5,10);

INSERT INTO Commande VALUES (40,'2026-03-01',15.00,1);

INSERT INTO Contenir VALUES (40,12,12,25.00),(40,30,1,9.99);

INSERT INTO Paiement VALUES (40,1,'2026-03-01',100,'carte'),(40,2,'2026-04-01',100,'carte'),(40,3,'2026-05-01',124.99,'carte');

INSERT INTO Transporteur VALUES (1,'Nessos','nessos@centaures.gr','+30 210 555 0202');

INSERT INTO Livraison VALUES (7,'2026-03-03','2026-03-03',1,1,'DOM'),(9,'2026-03-10',NULL,1,1,'DOM');

INSERT INTO Livrer VALUES (7,40,12,5),(9,40,12,4);

INSERT INTO Evaluer VALUES (1,12,4,'Très bonne lampe','2026-03-20');

INSERT INTO Recommander VALUES (1,12,'2026-03-21');
