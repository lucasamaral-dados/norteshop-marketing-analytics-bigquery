# NorteShop — Inteligência de Mercado & Marketing Analytics (BigQuery + Looker Studio)

Case ponta a ponta de **Inteligência de Mercado e Marketing Analytics** construído sobre 12 meses de dados simulados de e-commerce (**63.664 sessões**, **3.457 pedidos**, **2.484 clientes únicos**, **R$ 1,18 mi** em receita aprovada), integrando **Google BigQuery (SQL + View analítica)** e **Looker Studio**.

> *Todos os dados deste repositório são 100% simulados para fins de demonstração técnica.*

## 🔗 Painel Interativo ao Vivo
- **Dashboard no Looker Studio:** [Abrir painel interativo](https://lookerstudio.google.com/reporting/0b05e97b-c61d-4bd3-9790-531ba63f47fd/page/p_dztxb9q69d)
- **Portfólio completo:** [lucasamaral-dados.vercel.app](https://lucasamaral-dados.vercel.app/)

## 📊 Principais Achados de Negócio
- **Eficiência de Mídia (ROAS geral: 13,30×):** **Google Ads** lidera em receita (`R$ 343,1 mil`, ROAS `7,66×`), enquanto **Meta Ads** consome `41,8%` da verba (`R$ 37,0 mil`) com o menor retorno (`ROAS 5,58×` e conversão de `3,01%`).
- **Retenção e Conversão:** **E-mail** apresenta a maior taxa de conversão (`10,81%`) e maior retorno sobre investimento, comprovando o valor de réguas de recompra.
- **Funil Mobile × Desktop:** Mobile concentra ~68% das sessões (~43 mil), mas apresenta forte queda na etapa de checkout em comparação ao Desktop — prioridade clara de UX para elevar receita sem aumentar verba de mídia.
- **Margem Líquida Real (32,25%):** calculada descontando custo do produto e frete por categoria e região, permitindo priorizar canais e regiões realmente lucrativos.

## 📂 Arquivos do Projeto
- `norteshop-analise-bigquery.sql` — 6 consultas analíticas no **Google BigQuery** (`CTEs`, `LEFT JOIN`, `SAFE_DIVIDE`, `COUNTIF` e Window Function `LAG()`) + **View analítica `vw_performance_diaria`** para alimentar o Looker Studio sem blends pesados no front-end.
- `DICIONARIO-DE-DADOS.md` — Documentação das 3 tabelas (`campanhas_midia.csv`, `eventos_funil.csv`, `pedidos_clientes.csv`) e das perguntas de negócio.
- `campanhas_midia.csv`, `eventos_funil.csv`, `pedidos_clientes.csv` — Bases simuladas utilizadas no BigQuery.
