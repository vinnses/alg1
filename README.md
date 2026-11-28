# Laboratório de Algoritmos

Teste de mesa visual para vetores e matrizes, em Pascal. O **Playground** abre um editor vazio. **Exercícios** e **Provas** mostram enunciados, referências e as soluções verificadas disponíveis para abrir no Playground. **Reproduzir** inicia a animação e **Último passo** vai direto ao resultado.

A **Pilha** reúne variáveis, saídas e retornos por chamada. O topo mostra a chamada em execução e os quadros encerrados conservam os valores do momento do retorno. As variáveis globais aparecem em **Programa principal**. O resultado aparece em **Saída do programa**, abaixo da visualização. Em **Visualização → Ver tudo**, todos os vetores e matrizes ficam em destaque com os controles compactos no cabeçalho. A saída aparece ao chegar ao último passo.

Os enunciados, os PDFs e os casos são carregados sob demanda. Quando há amostra, aparecem a entrada e a saída esperada. O navegador compara a saída da solução com essa amostra. Questões sem amostra permanecem disponíveis para leitura e edição. Use **Abrir arquivo** e **Salvar código** para retomar o trabalho. O **Guia de uso** oferece exportação quando encontra rascunhos da versão anterior.

## Servir com Docker Compose

```sh
docker compose up -d --build
```

A configuração padrão escuta em `127.0.0.1:8086`. Use `ALG1_BIND` e `ALG1_PORT` para escolher a interface e a porta. Em Lilith, a implantação de desenvolvimento usa a interface da rede Tailscale. Ao mudar de host, use a interface que atende a rede desejada. O serviço web serve a interface e o diretório `content/` como arquivos estáticos.

### Publicar no Asmodeus

Em `/work/alg1`, inicie a configuração dedicada ao Tailscale Funnel.

```sh
docker compose -f compose.funnel.yaml up -d --build
docker compose -f compose.funnel.yaml exec -T tailscale tailscale funnel status
```

A chave de cadastro é lida do arquivo `/work/arg1_tailscale`. O volume `tailscale-state` preserva a identidade `alg1` entre reinicializações. O laboratório é servido pelo Funnel em [alg1.tail6629d6.ts.net](https://alg1.tail6629d6.ts.net/).

## Caderno, provas e ajuda de estudo

O caderno contém 87 exercícios do livro e um exercício original. A seção Prova reúne 69 PDFs da UFPR e um simulado original. Provas com soluções em programas independentes oferecem botões para abrir cada questão. Use o filtro **Com solução verificada** para localizar as atividades executáveis. O PDF 1995.1.2 termina no meio da quinta questão, e as quatro questões legíveis têm solução em Pascal. Os enunciados e originais permanecem disponíveis para consulta.

Para regenerar o catálogo, use `python tools/build-study.py caminho/do/livro.pdf caminho/das/provas content`. Rode `node --test tests/*.test.mjs` para verificar os vínculos, os arquivos originais e a execução no simulador. Com Free Pascal instalado, rode `python tools/verify-native-study.py` para recompilar as soluções e executar os mesmos casos no compilador. Os casos adicionais ficam em `tools/casos-adicionais.json`. O catálogo disponibiliza a primeira amostra de cada programa.

## Exemplos do livro

No Playground hospedado, abra **Exemplos do livro** para buscar por capítulo, figura, título ou nome de rotina. O índice e cada exemplo são carregados sob demanda. O catálogo cobre a Parte II de *Algoritmos e Estruturas de Dados I*, de Marcos Alexandre Castilho, Fabiano Silva e Daniel Weingaertner, com referência à página e à [edição da UFPR](https://www.inf.ufpr.br/marcos/livro_alg1/).

O catálogo separa o trecho publicado dos programas de demonstração que acrescentam um chamador e entradas. Os arquivos importados e baixados preservam o crédito. Os 126 itens publicados são executáveis no simulador. Uma rotina apresentada isoladamente é aberta com um programa principal que prepara os dados, chama a rotina e deixa seu resultado observável. O editor omite as diretivas acrescentadas aos demonstradores para compilação externa.

Para atualizar os dados, extraia os quadros com `python tools/index-book.py caminho/do/livro.pdf /tmp/alg1-inventario.json` (PyMuPDF), gere os programas com `python tools/build-book-examples.py content/exemplos /tmp/alg1-inventario.json` e atualize a classificação com `node tools/classify-book.mjs`. Em seguida, rode `node tools/compact-book.mjs` para reduzir capacidades verificadas. Verifique os exemplos com `node --test tests/*.test.mjs`. A suíte compara a saída com a referência produzida pelo Free Pascal e verifica propriedades de exemplos aleatórios e de programas cujo efeito é visível na memória.

## Abrir offline e testar

Abra [laboratorio-offline.html](dist/laboratorio-offline.html) para usar o Playground sem rede. Os modos com catálogo dependem da versão hospedada.

Após editar o site, execute `node build-offline.mjs` para atualizar a versão autocontida. Os testes do motor rodam com `node --test tests/engine.test.mjs`.

## Perfil de simulação

| Linguagem | Recursos iniciais |
| --- | --- |
| Pascal | `Integer` e `LongInt` de 32 bits, `Int64`, `QWord`, `Boolean`, `Real`, `Char`, `String` e `String[n]` com até 255 caracteres, registros aninhados e arrays de registros, `array` de faixa explícita, tipos nomeados, funções e procedimentos de primeiro nível, parâmetros por valor e `var`, `if`, `for`, `while`, `repeat`, `with` e `case`. A entrada usa `read` e `readln` e a saída usa `write` e `writeln`. Funções podem devolver o valor por atribuição ao próprio nome. |


O motor inclui `Sqrt`, `Round`, `Trunc`, `Randomize`, `Random` e os recursos de `CRT` usados pelos exemplos, `ClrScr`, `TextBackground` e a constante `Black`. A sequência de números aleatórios do navegador é própria do simulador.

O simulador sinaliza índices fora da faixa, divisão inteira por zero, valores indefinidos e resultados aritméticos fora da faixa de inteiros representada. Cada estrutura pode ter até 1.024 células. A simulação tem um limite de 24.000 registros. A correção das atividades compara os valores de saída separados por espaços ou quebras de linha.
