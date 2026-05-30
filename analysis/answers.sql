/*
Qual a média de valor total (total\_amount) recebido em um mês
considerando todos os yellow táxis da frota?
*/

/*
Qual a média de passageiros (passenger\_count) por cada hora do dia
que pegaram táxi no mês de maio considerando todos os táxis da
frota?
*/
SELECT
    HOUR(tpep_pickup_datetime) AS hora_dia,
    AVG(passenger_count) AS media_passageiros
FROM silver.default.taxi
WHERE YEAR(tpep_pickup_datetime) = 2023
  AND MONTH(tpep_pickup_datetime) = 5
GROUP BY HOUR(tpep_pickup_datetime)
ORDER BY hora_dia;