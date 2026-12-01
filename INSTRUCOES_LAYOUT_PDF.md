# Diretrizes de layout do PDF

## PDFs de referência

- `como deve ser a estrutura do documento.pdf`
- `o resultado pretendido.pdf`

Usar os PDFs apenas como referência de organização, alinhamento, campos e
separação visual dos blocos. Não extrair imagens embutidas, nem copiá-las ou
injetá-las no código, no PDF gerado ou em assets. Não sobrepor textos ou blocos
a imagens, nem posicionar conteúdo de modo que cause deslocamento ou
sobreposição.

## Cabeçalho e identificação

- Manter `REPÚBLICA DE ANGOLA`, `GOVERNO PROVINCIAL DA LUNDA-NORTE` e
  `GABINETE PROVINCIAL PARA O DESENVOLVIMENTO ECONÓMICO INTEGRADO` centralizados,
  em linhas próprias.
- Centralizar o título `FOLHA DE CÁLCULO DE PREÇOS` abaixo do cabeçalho
  institucional.
- Manter a identificação `EMPRESA`, `NIF` e referência num bloco separado,
  legível e sem sobreposição.
- Qualquer marca gráfica usada deve vir apenas de assets já existentes no app,
  nunca dos PDFs de referência; reservar espaço simétrico para que o cabeçalho
  continue centrado.

## Tabela e percentagens

Manter as colunas nesta ordem:

`NUMERO DE FACTURA`, `MERCADORIAS`, `QTD`, `KGS`, `UNID`,
`PREÇO DE COMPRA`, `D.T (%)`, `ENCARGOS GERAIS`, `P.C.A`,
`MARGEM DE LUCROS (%)`, `P.V.G`, `P.V.R`.

- O D.T. e a margem devem mostrar a percentagem ativa por produto e o respetivo
  valor calculado.
- A margem de lucro padrão é 20%; pode ser alterada para 25% ou para o valor
  aplicável ao cálculo. A alteração da apresentação não modifica as fórmulas
  dos totais, P.V.G ou P.V.R.
- Na tabela, `PREÇO DE COMPRA` apresenta a compra ajustada sem o frete adicional;
  `ENCARGOS GERAIS` apresenta o frete adicional; `P.C.A` mantém a base de custo
  já calculada pelo motor de preços.

## Totais e assinaturas

- Preservar os totais e os valores calculados pelo motor de preços.
- Deixar espaço em branco suficiente para assinatura manual acima da linha dos
  campos `ELABORADO POR`, `CONFERENTE` e
  `APROVADO COORDENADOR DA COMISSÃO`.
- Manter separação clara entre totais, área de assinatura e paginação.
