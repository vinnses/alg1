# Laboratório de Algoritmos

Teste de mesa visual para vetores e matrizes. Escolha C ou Pascal, carregue um exemplo ou cole um programa e acompanhe as leituras, escritas e mudanças de estado na linha do tempo. Use **Entrada e saída esperada** para fornecer dados lidos pelo programa e comparar sua saída com um caso de teste.

## Abrir

Abra [laboratorio-offline.html](dist/laboratorio-offline.html) no Chromium ou em um navegador compatível. O HTML inclui a interface e o simulador e funciona com a rede desligada. Para hospedagem estática, publique a pasta `dist/`. Para pré-visualizar essa pasta localmente, execute `python -m http.server --directory dist` e abra `http://localhost:8000`.

Após editar o site, execute `node build-offline.mjs` para atualizar a versão autocontida. Os testes do motor rodam com `node --test tests/engine.test.mjs`.

## Perfil de simulação

| Linguagem | Recursos iniciais |
| --- | --- |
| C | `int` de 32 bits, vetores e matrizes com dimensões constantes, lista de inicialização com chaves, funções definidas no código com parâmetros escalares e arrays, `if`, `while`, `for`, `return`, `break` e `continue`. A entrada usa `scanf` com `%d` e destinos como `&x` ou `&a[i][j]`. A saída usa `printf` com `%d`, `%i` e `%%`. |
| Pascal | Perfil ObjFPC com `Integer` e `LongInt` de 32 bits, `Boolean`, `array` de faixa explícita, tipos nomeados, funções e procedimentos de primeiro nível, parâmetros por valor e `var`, `if`, `for`, `while` e `repeat`. A entrada de inteiros usa `read` e `readln` e a saída usa `write` e `writeln`. |

As dimensões aceitam expressões constantes. Em C, use um literal ou um `#define` com inteiro decimal. Ponteiros, alocação dinâmica, ponto flutuante e bibliotecas gerais estão fora do recorte. Para simular C, defina `int main(void)` ou `int main()`. A execução didática avalia os operandos e os argumentos da esquerda para a direita quando C deixa a ordem em aberto. Use instruções separadas quando a ordem afetar o resultado.

O simulador sinaliza índices fora da faixa, divisão inteira por zero, valores indefinidos e resultados aritméticos fora da faixa de inteiros representada. Cada estrutura pode ter até 1.024 células. A simulação tem um limite de 12.000 passos. A comparação de saída ignora uma quebra de linha final.

## Prompts de estudo

A aba oferece três modelos copiáveis para tarefas diferentes. Comece escrevendo sua tentativa e, para o teste de mesa literal, informe uma entrada pequena. O site monta o texto localmente para que você escolha onde usá-lo.
