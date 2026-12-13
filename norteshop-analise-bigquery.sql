-- ============================================================================
-- NorteShop — Inteligência de Mercado & Marketing Analytics (Google BigQuery)
-- Autor: Lucas Amaral (github.com/lucasamaral-dados)
-- Base simulada: 01/07/2025 a 30/06/2026 (12 meses)
-- ============================================================================

-- Q1: ROAS, CAC e Ticket Médio por Canal (CTEs + LEFT JOIN + SAFE_DIVIDE)
WITH midia AS (
  SELECT
    canal,
    ROUND(SUM(investimento_brl), 2) AS investimento_brl,
    SUM(cliques) AS cliques
  FROM `norteshop.campanhas_midia`
  GROUP BY canal
),
vendas AS (
  SELECT
    canal,
    COUNT(DISTINCT pedido_id) AS pedidos_aprovados,
    COUNT(DISTINCT cliente_id) AS clientes_unicos,
    ROUND(SUM(receita_brl), 2) AS receita_brl
  FROM `norteshop.pedidos_clientes`
  WHERE status = 'Aprovado'
  GROUP BY canal
)
SELECT
  m.canal,
  m.investimento_brl,
  v.pedidos_aprovados,
  v.receita_brl,
  ROUND(SAFE_DIVIDE(v.receita_brl, m.investimento_brl), 2) AS roas,
  ROUND(SAFE_DIVIDE(m.investimento_brl, v.clientes_unicos), 2) AS cac_brl,
  ROUND(SAFE_DIVIDE(v.receita_brl, v.pedidos_aprovados), 2) AS ticket_medio_brl
FROM midia m
LEFT JOIN vendas v ON v.canal = m.canal
ORDER BY receita_brl DESC;

-- Q2: Funil de Conversão — Mobile vs Desktop (estilo GA4)
SELECT
  dispositivo,
  SUM(sessoes) AS sessoes,
  SUM(visualizacoes_produto) AS views_produto,
  SUM(adicoes_carrinho) AS carrinho,
  SUM(inicio_checkout) AS checkout,
  SUM(compras) AS compras,
  ROUND(100 * SAFE_DIVIDE(SUM(compras), SUM(sessoes)), 2) AS taxa_conversao_geral_pct,
  ROUND(100 * SAFE_DIVIDE(SUM(compras), SUM(inicio_checkout)), 2) AS conversao_checkout_pct
FROM `norteshop.eventos_funil`
GROUP BY dispositivo
ORDER BY sessoes DESC;

-- Q3: Sazonalidade Mensal da Receita com Window Function LAG()
WITH receita_mensal AS (
  SELECT
    FORMAT_DATE('%Y-%m', data_pedido) AS ano_mes,
    COUNT(DISTINCT pedido_id) AS pedidos,
    ROUND(SUM(receita_brl), 2) AS receita_brl
  FROM `norteshop.pedidos_clientes`
  WHERE status = 'Aprovado'
  GROUP BY ano_mes
)
SELECT
  ano_mes,
  pedidos,
  receita_brl,
  LAG(receita_brl) OVER (ORDER BY ano_mes) AS receita_mes_anterior,
  ROUND(
    100 * SAFE_DIVIDE(
      receita_brl - LAG(receita_brl) OVER (ORDER BY ano_mes),
      LAG(receita_brl) OVER (ORDER BY ano_mes)
    ),
    1
  ) AS variacao_mom_pct
FROM receita_mensal
ORDER BY ano_mes;

-- Q4: Taxa de Recompra e LTV Médio por Canal (CTE por cliente)
WITH cliente_canal AS (
  SELECT
    canal,
    cliente_id,
    COUNT(DISTINCT pedido_id) AS qtd_pedidos,
    SUM(receita_brl) AS receita_cliente
  FROM `norteshop.pedidos_clientes`
  WHERE status = 'Aprovado'
  GROUP BY canal, cliente_id
)
SELECT
  canal,
  COUNT(*) AS clientes_unicos,
  COUNTIF(qtd_pedidos > 1) AS clientes_recorrentes,
  ROUND(100 * SAFE_DIVIDE(COUNTIF(qtd_pedidos > 1), COUNT(*)), 1) AS taxa_recompra_pct,
  ROUND(AVG(receita_cliente), 2) AS ltv_medio_brl
FROM cliente_canal
GROUP BY canal
ORDER BY taxa_recompra_pct DESC;

-- Q5: Margem Líquida Real por Categoria e Região (Receita - Custo - Frete)
SELECT
  categoria,
  regiao,
  COUNT(DISTINCT pedido_id) AS pedidos,
  ROUND(SUM(receita_brl), 2) AS receita_brl,
  ROUND(SUM(custo_produto_brl), 2) AS custo_produto_brl,
  ROUND(SUM(frete_brl), 2) AS frete_brl,
  ROUND(SUM(receita_brl - custo_produto_brl - frete_brl), 2) AS margem_liquida_brl,
  ROUND(
    100 * SAFE_DIVIDE(SUM(receita_brl - custo_produto_brl - frete_brl), SUM(receita_brl)),
    1
  ) AS margem_liquida_pct
FROM `norteshop.pedidos_clientes`
WHERE status = 'Aprovado'
GROUP BY categoria, regiao
ORDER BY margem_liquida_brl DESC;

-- Q6: Impacto Financeiro de Pedidos Cancelados por Canal e Dispositivo
SELECT
  canal,
  dispositivo,
  COUNT(*) AS total_pedidos,
  COUNTIF(status = 'Cancelado') AS pedidos_cancelados,
  ROUND(100 * SAFE_DIVIDE(COUNTIF(status = 'Cancelado'), COUNT(*)), 2) AS taxa_cancelamento_pct,
  ROUND(SUM(IF(status = 'Cancelado', receita_brl, 0)), 2) AS receita_perdida_brl
FROM `norteshop.pedidos_clientes`
GROUP BY canal, dispositivo
ORDER BY receita_perdida_brl DESC;


-- VIEW ANALÍTICA: Camada consolidada diária por canal para alimentar o Looker Studio
CREATE OR REPLACE VIEW `norteshop.vw_performance_diaria` AS
WITH midia AS (
  SELECT data, canal, SUM(impressoes) AS impressoes, SUM(cliques) AS cliques, SUM(investimento_brl) AS investimento_brl
  FROM `norteshop.campanhas_midia`
  GROUP BY data, canal
),
funil AS (
  SELECT data, canal, SUM(sessoes) AS sessoes, SUM(visualizacoes_produto) AS views_produto,
         SUM(adicoes_carrinho) AS carrinho, SUM(inicio_checkout) AS checkout, SUM(compras) AS compras_funil
  FROM `norteshop.eventos_funil`
  GROUP BY data, canal
),
vendas AS (
  SELECT data_pedido AS data, canal,
         COUNT(DISTINCT pedido_id) AS pedidos_aprovados,
         COUNT(DISTINCT cliente_id) AS clientes_unicos,
         SUM(receita_brl) AS receita_brl,
         SUM(custo_produto_brl) AS custo_produto_brl,
         SUM(frete_brl) AS frete_brl,
         SUM(receita_brl - custo_produto_brl - frete_brl) AS margem_liquida_brl
  FROM `norteshop.pedidos_clientes`
  WHERE status = 'Aprovado'
  GROUP BY data_pedido, canal
)
SELECT
  m.data,
  m.canal,
  m.impressoes,
  m.cliques,
  ROUND(m.investimento_brl, 2) AS investimento_brl,
  IFNULL(f.sessoes, 0) AS sessoes,
  IFNULL(f.views_produto, 0) AS views_produto,
  IFNULL(f.carrinho, 0) AS carrinho,
  IFNULL(f.checkout, 0) AS checkout,
  IFNULL(v.pedidos_aprovados, 0) AS pedidos_aprovados,
  IFNULL(v.clientes_unicos, 0) AS clientes_unicos,
  ROUND(IFNULL(v.receita_brl, 0), 2) AS receita_brl,
  ROUND(IFNULL(v.custo_produto_brl, 0), 2) AS custo_produto_brl,
  ROUND(IFNULL(v.frete_brl, 0), 2) AS frete_brl,
  ROUND(IFNULL(v.margem_liquida_brl, 0), 2) AS margem_liquida_brl
FROM midia m
LEFT JOIN funil f ON f.data = m.data AND f.canal = m.canal
LEFT JOIN vendas v ON v.data = m.data AND v.canal = m.canal;
