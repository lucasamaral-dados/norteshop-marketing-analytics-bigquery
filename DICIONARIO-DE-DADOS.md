# NorteShop — Base Simulada de Inteligência de Mercado & Marketing Analytics

> **Aviso de transparência:** Todos os dados desta pasta são 100% simulados para fins de portfólio técnico (BigQuery + SQL + Looker Studio).

## Período e Volume
- **Período:** 01/07/2025 a 30/06/2026 (12 meses completos)
- **Sessões totais:** 63.664
- **Pedidos gerados:** 3.457
- **Clientes únicos:** 2.484
- **Investimento total em mídia:** R$ 88.361,52
- **Receita aprovada total:** R$ 1.175.199,18

---

## Dicionário das 3 Tabelas

### 1. `campanhas_midia.csv` (1825 linhas)
Performance diária de mídia paga e orgânica por canal.
- `data`: data (YYYY-MM-DD)
- `canal`: `Google Ads`, `Meta Ads`, `Organico`, `Email`, `Afiliados`
- `impressoes`: total de impressões no dia
- `cliques`: total de cliques no dia
- `investimento_brl`: valor investido no canal em reais (R$)

### 2. `eventos_funil.csv` (3650 linhas)
Funil de conversão diário (estilo GA4) aberto por canal e dispositivo.
- `data`: data (YYYY-MM-DD)
- `canal`: canal de aquisição
- `dispositivo`: `Mobile` ou `Desktop`
- `sessoes`: total de sessões iniciadas
- `visualizacoes_produto`: sessões que visualizaram página de produto
- `adicoes_carrinho`: sessões que adicionaram item ao carrinho
- `inicio_checkout`: sessões que iniciaram o checkout
- `compras`: compras concluídas naquela fatia

### 3. `pedidos_clientes.csv` (3457 linhas)
Base transacional de pedidos para análise de receita, margem, região, categoria e recompra (LTV).
- `pedido_id`: identificador único do pedido (`PED-10001`...)
- `data_pedido`: data do pedido (YYYY-MM-DD)
- `cliente_id`: identificador único do cliente (`CLI-5001`...)
- `canal`: canal de aquisição do pedido
- `dispositivo`: `Mobile` ou `Desktop`
- `regiao`: `Sudeste`, `Sul`, `Nordeste`, `Centro-Oeste`, `Norte`
- `categoria`: `Eletronicos`, `Casa & Cozinha`, `Moda & Acessorios`, `Esporte & Lazer`
- `receita_brl`: valor bruto do pedido (R$)
- `custo_produto_brl`: custo do produto (R$)
- `frete_brl`: custo de frete (R$)
- `status`: `Aprovado` ou `Cancelado`

---

## As 6 Perguntas de Negócio que Vamos Responder no BigQuery (Passo 2)
1. **ROAS e CAC por canal:** qual canal gera mais receita por real investido e onde estamos queimando verba?
2. **Funil de conversão (Mobile × Desktop):** onde exatamente o cliente abandona a compra?
3. **Sazonalidade mensal com `LAG()`:** qual a variação percentual mês a mês (MoM) da receita?
4. **Recompra e LTV por canal:** qual canal traz clientes fiéis (que compram mais de 1 vez)?
5. **Margem líquida por categoria e região:** descontando custo do produto e frete, onde está o lucro real?
6. **Impacto de cancelamentos:** quanto de receita está sendo perdida em pedidos cancelados?
