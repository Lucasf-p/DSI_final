# DSI_final
Projeto individual para a cadeira de DSI da UFRPE.

Aplicativo Flutter para cadastro de clientes de cartão de crédito e de suas faturas mensais, com persistência no Firebase Realtime Database. O tema é o mesmo do projeto de PISI3 (dataset Default of Credit Card Clients), e os códigos de sexo, escolaridade, estado civil e status de pagamento seguem os do dataset.

## Funcionalidades

CRUD completo de clientes: listagem com busca por nome, cadastro, edição e exclusão com confirmação.

Objeto composto: cada cliente (entidade forte) possui uma coleção de faturas mensais (entidades fracas). Na tela de detalhe do cliente é possível cadastrar, editar e excluir faturas.

Resumo financeiro do cliente calculado a partir das faturas: total faturado, total pago, saldo devedor, meses em atraso e uso do limite na última fatura.

Validação dos formulários (nome, idade entre 18 e 100 anos, limite maior que zero, ano da fatura e valores).

## Modelo de dados

Cliente: nome, sexo, idade, escolaridade, estado civil, limite de crédito e lista de faturas.

Fatura: mês, ano, valor da fatura, valor pago e status de pagamento. A fatura não tem identificador próprio: ela é identificada pelo cliente e pela competência (por exemplo 2005-09). Por isso:

Um cliente não pode ter duas faturas na mesma competência.

As faturas só são acessadas a partir do cliente.

A exclusão de um cliente exclui todas as suas faturas na mesma operação.

Estrutura no Realtime Database:

```
clientes/
  {idCliente}: { nome, sexo, idade, escolaridade, estadoCivil, limiteCredito }
faturas/
  {idCliente}/
    {AAAA-MM}: { ano, mes, valorFatura, valorPago, status }
```

## Estrutura do código

```
lib/
  main.dart                          inicialização do Firebase e do app
  firebase_options.dart              configuração do projeto Firebase
  modelos/                           Cliente, Fatura e enums
  repositorios/
    repositorio_clientes.dart        interface do repositório
    repositorio_clientes_firebase.dart   implementação com Realtime Database
    repositorio_clientes_memoria.dart    implementação em memória (usada nos testes)
  controladores/                     ChangeNotifier da lista e do detalhe
  telas/                             lista, detalhe e formulários
  widgets/formatadores.dart          formatação de valores
test/
  widget_test.dart
```

As telas dependem apenas da interface do repositório, por isso a troca entre memória e Firebase não exige mudanças nas telas.

## Como executar

Requisitos: Flutter 3.35 ou superior e Google Chrome.

```
flutter pub get
flutter run -d chrome
```

O Firebase está configurado apenas para web. As regras do banco estão em modo de teste.

## Testes

```
flutter test
```

São 12 testes, todos usando o repositório em memória (não alteram o banco):

Modelos: conversão de cliente e fatura para mapa e de volta, identificação da fatura pela competência e cálculo dos totais do cliente.

Repositório: CRUD de clientes, CRUD de faturas dentro do cliente (incluindo troca de competência), exclusão em cascata e bloqueio de fatura para cliente inexistente.

Controlador de detalhe: bloqueio de duas faturas na mesma competência.

Telas: cadastro, busca e exclusão de cliente; validação dos campos obrigatórios; cadastro e exclusão de fatura pela tela de detalhe; aviso de fatura duplicada.
