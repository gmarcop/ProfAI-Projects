/* INDICATORI COMPORTAMENTALI DA CALCOLARE */

# 1. INDICATORI DI BASE (età)

DROP TEMPORARY TABLE IF EXISTS clienti_eta; 
CREATE TEMPORARY TABLE clienti_eta AS
SELECT
id_cliente,
nome,
cognome,
ROUND(DATEDIFF(CURRENT_DATE(), data_nascita) / 365) AS eta
FROM banca.cliente
ORDER BY 1;


# EXTRA: se volessi calcolare l'età media di tutti i clienti 
SELECT 
ROUND(AVG(DATEDIFF(CURRENT_DATE(), data_nascita) / 365)) AS eta_media
FROM banca.cliente;
--------------------------------------------------------------

# 2. INDICATORI SULLE TRANSAZIONI

## 2.1 numero transaziONi in uscita (-) su tutti i cONti

DROP TEMPORARY TABLE IF EXISTS numero_uscite_totali; 
CREATE TEMPORARY TABLE numero_uscite_totali AS
SELECT
clt.id_cliente,
nome,
cognome,
COUNT(trs.id_tipo_trans) AS numero_uscite
FROM banca.transazioni trs
INNER JOIN banca.conto cnt
ON trs.id_conto = cnt.id_conto
INNER JOIN banca.cliente clt 
ON cnt.id_cliente = clt.id_cliente
WHERE id_tipo_trans IN (3,4,5,6,7)
GROUP BY 1,2,3
ORDER BY numero_uscite DESC;

## 2.2 numero transaziONi in entrata (+) su tutti i cONti

DROP TEMPORARY TABLE IF EXISTS numero_entrate_totali; 
CREATE TEMPORARY TABLE numero_entrate_totali AS
SELECT
clt.id_cliente,
nome,
cognome,
COUNT(trs.id_tipo_trans) AS numero_entrate
FROM banca.transazioni trs
INNER JOIN banca.conto cnt
ON trs.id_conto = cnt.id_conto
INNER JOIN banca.cliente clt 
ON cnt.id_cliente = clt.id_cliente
WHERE id_tipo_trans IN (0,1,2)
GROUP BY 1,2,3
ORDER BY numero_entrate DESC;

## 2.3 importo totale transato in uscita su tutti i cONti

# in questo caso uso l'ordine crescente per vedere chi ha avuto maggior negativo

DROP TEMPORARY TABLE IF EXISTS importo_uscite_totali; 
CREATE TEMPORARY TABLE importo_uscite_totali AS
SELECT 
clt.id_cliente,
nome,
cognome,
CONCAT(ROUND(SUM(importo)), ' €') AS totale_importo_uscita
FROM banca.transazioni trs
INNER JOIN banca.conto cnt
ON trs.id_conto = cnt.id_conto
INNER JOIN banca.cliente clt 
ON cnt.id_cliente = clt.id_cliente
WHERE id_tipo_trans IN (3,4,5,6,7)
GROUP BY 1,2,3
ORDER BY SUM(importo) ASC;



## 2.4 importo totale transato in entrata su tutti i cONti

DROP TEMPORARY TABLE IF EXISTS importo_entrate_totali; 
CREATE TEMPORARY TABLE importo_entrate_totali AS
SELECT 
clt.id_cliente,
nome,
cognome,
CONCAT('+', ROUND(SUM(importo)), ' €') AS totale_importo_entrata
FROM banca.transazioni trs
INNER JOIN banca.conto cnt
ON trs.id_conto = cnt.id_conto
INNER JOIN banca.cliente clt 
ON cnt.id_cliente = clt.id_cliente
WHERE id_tipo_trans IN (0,1,2)
GROUP BY 1,2,3
ORDER BY SUM(importo) DESC;

--------------------------------------------------------------

# 3. INDICATORI SUI CONTI

## 3.1 numero totale cONti posseduti 

DROP TEMPORARY TABLE IF EXISTS numero_totale_conti; 
CREATE TEMPORARY TABLE numero_totale_conti AS
SELECT
clt.id_cliente,
nome, 
cognome,
COUNT(DISTINCT id_conto) AS numero_conti
FROM banca.conto cnt
INNER JOIN banca.cliente clt
ON cnt.id_cliente = clt.id_cliente
GROUP BY 1,2,3
ORDER BY numero_conti DESC;

## 3.2 numero di cONti posseduti per tipologia 

DROP TEMPORARY TABLE IF EXISTS numero_tipologia_conti; 
CREATE TEMPORARY TABLE numero_tipologia_conti AS
SELECT
clt.id_cliente, 
nome, 
cognome,
COUNT(CASE WHEN id_tipo_conto = 0 THEN id_conto ELSE NULL END) AS conto_base,
COUNT(CASE WHEN id_tipo_conto = 1 THEN id_conto ELSE NULL END) AS conto_business,
COUNT(CASE WHEN id_tipo_conto = 2 THEN id_conto ELSE NULL END) AS conto_privati, 
COUNT(CASE WHEN id_tipo_conto = 3 THEN id_conto ELSE NULL END) AS conto_famiglie
FROM banca.conto cnt
INNER JOIN banca.cliente clt
ON cnt.id_cliente = clt.id_cliente
GROUP BY 1,2,3
ORDER BY 1;

--------------------------------------------------------------

# 4. INDICATORI SULLE TRANSAZIONI PER TIPOLOGIA DI CONTO

## 4.1 numero di transaziONi in uscita per tipologia di cONto

DROP TEMPORARY TABLE IF EXISTS numero_uscite_tipologia_conto; 
CREATE TEMPORARY TABLE numero_uscite_tipologia_conto AS
SELECT 
clt.id_cliente,
nome,
cognome, 
COUNT(CASE WHEN id_tipo_conto = 0 THEN cnt.id_conto ELSE NULL END) AS num_uscite_conto_base,
COUNT(CASE WHEN id_tipo_conto = 1 THEN cnt.id_conto ELSE NULL END) AS num_uscite_conto_business,
COUNT(CASE WHEN id_tipo_conto = 2 THEN cnt.id_conto ELSE NULL END) AS num_uscite_conto_privati,
COUNT(CASE WHEN id_tipo_conto = 3 THEN cnt.id_conto ELSE NULL END) AS num_uscite_conto_famiglie
FROM banca.transazioni trs
INNER JOIN banca.conto cnt
ON trs.id_conto = cnt.id_conto
INNER JOIN banca.cliente clt 
ON cnt.id_cliente = clt.id_cliente
WHERE id_tipo_trans IN (3,4,5,6,7)
GROUP BY 1,2,3
ORDER BY 1;

## 4.2 numero di transaziONi in entrata per tipologia di cONto

DROP TEMPORARY TABLE IF EXISTS numero_entrate_tipologia_conto; 
CREATE TEMPORARY TABLE numero_entrate_tipologia_conto AS
SELECT 
clt.id_cliente,
nome,
cognome, 
COUNT(CASE WHEN id_tipo_conto = 0 THEN cnt.id_conto ELSE NULL END) AS num_entrate_conto_base,
COUNT(CASE WHEN id_tipo_conto = 1 THEN cnt.id_conto ELSE NULL END) AS num_entrate_conto_business,
COUNT(CASE WHEN id_tipo_conto = 2 THEN cnt.id_conto ELSE NULL END) AS num_entrate_conto_privati, 
COUNT(CASE WHEN id_tipo_conto = 3 THEN cnt.id_conto ELSE NULL END) AS num_entrate_conto_famiglie
FROM banca.transazioni trs
INNER JOIN banca.conto cnt
ON trs.id_conto = cnt.id_conto
INNER JOIN banca.cliente clt 
ON cnt.id_cliente = clt.id_cliente
WHERE id_tipo_trans IN (0,1,2)
GROUP BY 1,2,3
ORDER BY 1;

## 4.3 importo transato in uscita per tipologia di cONto

DROP TEMPORARY TABLE IF EXISTS importo_uscite_tipologia_conto; 
CREATE TEMPORARY TABLE importo_uscite_tipologia_conto AS
SELECT 
clt.id_cliente,
nome,
cognome, 
CONCAT(ROUND(SUM(CASE WHEN id_tipo_conto = 0 THEN importo ELSE NULL END)),' €') AS uscite_conto_base,
CONCAT(ROUND(SUM(CASE WHEN id_tipo_conto = 1 THEN importo ELSE NULL END)),' €') AS uscite_conto_business,
CONCAT(ROUND(SUM(CASE WHEN id_tipo_conto = 2 THEN importo ELSE NULL END)),' €') AS uscite_conto_privati,
CONCAT(ROUND(SUM(CASE WHEN id_tipo_conto = 3 THEN importo ELSE NULL END)),' €') AS uscite_conto_famiglie
FROM banca.transazioni trs
INNER JOIN banca.conto cnt
ON trs.id_conto = cnt.id_conto
INNER JOIN banca.cliente clt 
ON cnt.id_cliente = clt.id_cliente
WHERE id_tipo_trans IN (3,4,5,6,7)
GROUP BY 1,2,3
ORDER BY 1;

## 4.4 importo transato in entrata per tipologia di cONto

DROP TEMPORARY TABLE IF EXISTS importo_entrate_tipologia_conto; 
CREATE TEMPORARY TABLE importo_entrate_tipologia_conto AS
SELECT 
clt.id_cliente,
nome,
cognome, 
CONCAT('+',ROUND(SUM(CASE WHEN id_tipo_conto = 0 THEN importo ELSE NULL END)),' €') AS entrate_conto_base,
CONCAT('+',ROUND(SUM(CASE WHEN id_tipo_conto = 1 THEN importo ELSE NULL END)),' €') AS entrate_conto_business,
CONCAT('+',ROUND(SUM(CASE WHEN id_tipo_conto = 2 THEN importo ELSE NULL END)),' €') AS entrate_conto_privati,
CONCAT('+',ROUND(SUM(CASE WHEN id_tipo_conto = 3 THEN importo ELSE NULL END)),' €') AS entrate_conto_famiglie
FROM banca.transazioni trs
INNER JOIN banca.conto cnt
ON trs.id_conto = cnt.id_conto
INNER JOIN banca.cliente clt 
ON cnt.id_cliente = clt.id_cliente
WHERE id_tipo_trans IN (0,1,2)
GROUP BY 1,2,3
ORDER BY 1;



## CREAZIONE TABELLA DENORMALIZZATA CON TUTTI GLI INDICATORI

CREATE TABLE tabella_finale AS
SELECT
eta.*,
usc_tot.numero_uscite,
ent_tot.numero_entrate,
imp_usc_tot.totale_importo_uscita,
imp_ent_tot.totale_importo_entrata,
cnt_tot.numero_conti,
cnt_tip.conto_base, cnt_tip.conto_business, cnt_tip.conto_privati, cnt_tip.conto_famiglie,
usc_cnt_tip.num_uscite_conto_base, usc_cnt_tip.num_uscite_conto_business, usc_cnt_tip.num_uscite_conto_privati, usc_cnt_tip.num_uscite_conto_famiglie,
ent_cnt_tip.num_entrate_conto_base, ent_cnt_tip.num_entrate_conto_business, ent_cnt_tip.num_entrate_conto_privati, ent_cnt_tip.num_entrate_conto_famiglie,
imp_usc_tip.uscite_conto_base, imp_usc_tip.uscite_conto_business, imp_usc_tip.uscite_conto_privati, imp_usc_tip.uscite_conto_famiglie, 
imp_ent_tip.entrate_conto_base, imp_ent_tip.entrate_conto_business, imp_ent_tip.entrate_conto_privati, imp_ent_tip.entrate_conto_famiglie 

FROM clienti_eta eta
INNER JOIN numero_uscite_totali usc_tot
ON eta.id_cliente = usc_tot.id_cliente
INNER JOIN numero_entrate_totali ent_tot
ON eta.id_cliente = ent_tot.id_cliente
INNER JOIN importo_uscite_totali imp_usc_tot
ON eta.id_cliente = imp_usc_tot.id_cliente
INNER JOIN importo_entrate_totali imp_ent_tot
ON eta.id_cliente = imp_ent_tot.id_cliente
INNER JOIN numero_totale_conti cnt_tot
ON eta.id_cliente = cnt_tot.id_cliente
INNER JOIN numero_tipologia_conti cnt_tip
ON eta.id_cliente = cnt_tip.id_cliente
INNER JOIN numero_uscite_tipologia_conto usc_cnt_tip
ON eta.id_cliente = usc_cnt_tip.id_cliente
INNER JOIN numero_entrate_tipologia_conto ent_cnt_tip
ON eta.id_cliente = ent_cnt_tip.id_cliente
INNER JOIN importo_uscite_tipologia_conto imp_usc_tip
ON eta.id_cliente = imp_usc_tip.id_cliente
INNER JOIN importo_entrate_tipologia_conto imp_ent_tip
ON eta.id_cliente = imp_ent_tip.id_cliente
;

select * from tabella_finale