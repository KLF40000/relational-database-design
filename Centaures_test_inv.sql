SET search_path TO "Centaures";
-- Chaque instruction doit être refusée

INSERT INTO Adresse (no_client,code_type,nature) VALUES (1,'DOM','P');                -- type déjà utilisé (CT.01)

INSERT INTO Adresse_virtuelle (no_client,code_type,courriel_livraison) VALUES (1,'DOM','x@y.gr'); -- adresse physique déclarée virtuelle (X)

INSERT INTO Produit_virtuel (no_produit,url_distribution) VALUES (12,'https://x.gr/12');  -- produit physique déclaré virtuel (X)

INSERT INTO Livraison VALUES (11,'2026-03-17',NULL,1,1,'COUR');                          -- livraison vers adresse virtuelle

INSERT INTO Livrer VALUES (9,40,30,1);                                                    -- produit virtuel livré

INSERT INTO Livrer VALUES (9,40,99,1);                                                    -- produit hors commande (CT.04)

INSERT INTO Evaluer VALUES (1,30,6,NULL,'2026-03-20');                                    -- 6 étoiles (CT.07)

INSERT INTO Contenir VALUES (40,99,0,1);                                                  -- quantité nulle

INSERT INTO Paiement VALUES (40,0,'2026-03-01',10,'carte');                               -- paiement n° 0

INSERT INTO Client VALUES (2,'Pholos','X','chiron@olympe.gr','+30 210 555 0303');         -- courriel en double (CT.11)

INSERT INTO Client VALUES (3,'Pholos','X','pas-un-courriel','+30 210 555 0303');          -- courriel invalide

INSERT INTO Stocker VALUES (30,1,5,1);                                                    -- stock d'un produit virtuel
