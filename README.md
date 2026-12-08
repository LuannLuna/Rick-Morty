# Rick & Morty Explorer

Olá! Este é um app iOS que lista e mostra os detalhes dos personagens de *Rick and Morty*, usando a [Rick and Morty API](https://rickandmortyapi.com/documentation) (REST).

O app tem:

- Lista com imagem e nome, paginação, busca por nome e filtro por status.
- Detalhe do personagem.
- Favoritos que continuam salvos depois de fechar o app.
- Estados de carregando, vazio e erro.
- Última lista disponível sem conexão.

## Como rodar

Você vai precisar do Xcode 27 e de um iPhone (ou simulador) com iOS 27. Não tem nenhuma dependência externa.

1. Abra o `RickandMorty/RickandMorty.xcodeproj`.
2. Selecione o scheme `RickandMorty` e um simulador de iPhone com iOS 27.
3. Rode com `⌘R` e execute os testes com `⌘U`.

## Decisões

- **SwiftUI e MVVM-C**, como o enunciado prefere. A navegação fica em Coordinators, e as telas não conhecem os destinos.
- **iOS 27 como versão mínima.** É um projeto novo, sem usuários em versões antigas. Assim eu posso usar o cache nativo do `AsyncImage`, sem precisar de uma biblioteca de imagens.
- **Swift 6.** O compilador ajuda a verificar a segurança de concorrência, e o isolamento padrão é o `MainActor`.
- **REST**, como o enunciado indica.
- **Nenhuma biblioteca externa**, visto que a própria plataforma já cobre o que o app precisa.

## Arquitetura

- **Apresentação:** as Views só desenham o estado e repassam as ações. As ViewModels (`CharacterListViewModel` e `FavoritesStore`) guardam o estado e as regras da tela.
- **Navegação:** cada aba tem um `TabCoordinator`, que é dono do caminho (`path`). As telas só avisam o que foi tocado, o Coordinator decide para onde ir, e o `CoordinatorView` é o único que conhece os destinos. O `AppCoordinator` monta as ViewModels.
- **Dados:** as ViewModels dependem dos protocolos `CharacterRepository` e `FavoritesRepository`. As implementações (API e SwiftData) são criadas na camada `App`, então nos testes eu troco por versões falsas.

## Dados e concorrência

- A API é acessada com `URLSession` e async/await.
- A requisição e o decode rodam fora do `MainActor` (`@concurrent`), então a UI não trava.
- Os erros são tipados (`CharacterError`): sem conexão, não encontrado, erro do servidor, resposta inválida e cancelado.
- Quando a busca não encontra nada, a API responde 404. Eu trato como lista vazia, não como erro.
- A API manda um cache de 90 dias, então eu ignoro o cache local nas requisições. Assim o "tentar novamente" e a atualização trazem dados novos.

## Lista e estados

- A ViewModel da lista é `@Observable` e roda no `MainActor`. O estado da tela é um enum (carregando, lista, vazio ou erro), então não existem combinações contraditórias.
- A próxima página começa a carregar quando faltam 5 itens. Se falhar, a lista continua na tela e aparece o botão para tentar de novo.
- Se eu atualizar a lista enquanto uma página ainda está carregando, a resposta antiga é descartada.
- O servidor limita muitas requisições seguidas (erro 429). Então tanto as páginas quanto as imagens tentam de novo sozinhas, com um intervalo cada vez maior. O erro só aparece se todas as tentativas falharem.

## Offline

- A lista carregada é salva em um arquivo JSON na pasta Caches. Sem conexão, ela aparece com um aviso, e puxar para atualizar busca os dados de novo.
- Eu escolhi um arquivo em vez do SwiftData porque é uma cópia descartável, que eu sempre leio e escrevo inteira. O sistema pode apagar a pasta Caches, e para um cache tudo bem.
- Só a lista completa é salva. Resultados de busca e de filtro não, então sem conexão eles mostram o erro.
- Sem conexão não tem paginação. As imagens dependem do que ainda estiver no cache de imagens.

## Busca

- A busca é feita no servidor e espera uma pausa de 400 ms na digitação, para não fazer uma requisição por letra.
- Eu uso o `.task(id:)` do SwiftUI: quando o texto muda, a tarefa anterior é cancelada, inclusive a requisição em andamento.
- Além do cancelamento, a ViewModel descarta respostas antigas, então um resultado atrasado não sobrescreve o novo.
- O filtro por status (vivo, morto ou desconhecido) também é feito no servidor e combina com a busca. Ao escolher um status, a busca acontece na hora, sem a espera da digitação.
- A paginação mantém o nome buscado e o status, e limpar o campo volta para a lista completa na hora.

## Detalhe e navegação

- A linha da lista é um botão que chama `onSelect`, então a lista não conhece a tela de detalhe. Como não é um `NavigationLink`, eu desenho o indicador de seta.
- A API já devolve na lista todos os dados que o detalhe mostra. Então eu passo o personagem adiante, sem uma nova requisição e sem estado de carregamento. Por isso essa tela não tem uma ViewModel própria, só usa a dos favoritos.
- O status aparece com ícone e texto, para não depender só de uma imagem.
- Quando a API manda `unknown` como origem ou localização, eu mostro "Desconhecida".

## Favoritos

- Eu uso SwiftData, que já vem na plataforma.
- Ao favoritar, eu guardo uma cópia dos dados do personagem. Assim a lista de favoritos abre sem requisição, porém os dados não se atualizam sozinhos.
- O `FavoritesStore` é a ViewModel compartilhada entre o detalhe e a aba, então as duas telas ficam sempre iguais.
- As operações rodam no `MainActor`, visto que o volume de dados é pequeno.
- Se o banco não abrir ou não salvar, o app mostra um erro em vez de fechar ou ignorar a falha.

## Acessibilidade

- Os textos usam os estilos do sistema, então acompanham o Dynamic Type. Nos tamanhos maiores, a linha da lista passa o nome para baixo da imagem.
- Os botões só com ícone (filtro e favorito) têm um nome para o VoiceOver, e o filtro também informa o status escolhido.
- As imagens são ignoradas pelo VoiceOver, visto que o nome já identifica o personagem. A linha é lida como um item só.
- No detalhe, o VoiceOver lê o rótulo e o valor juntos, como "Status, Vivo".
- Nos favoritos vazios, o título e a explicação são lidos como um item só.

## Organização

As pastas seguem as camadas:

- `App`: entrada do app e composição.
- `Domain`: modelos e protocolos.
- `Data`: API e persistência.
- `Features`: telas e ViewModels.
- `Shared`: componentes.

Os textos da interface ficam no String Catalog (`Localizable.xcstrings`), com chaves como `characterList.search.prompt`. No código eu uso os símbolos que o Xcode gera a partir delas (`.characterListSearchPrompt`), então um erro de digitação quebra o build em vez de aparecer na tela.

## Testes

Os testes unitários usam Swift Testing e cobrem:

- A API, com um `URLProtocol` falso e sem acessar a rede: decode, erros e a nova tentativa no 429.
- A ViewModel da lista: paginação, busca, estados e respostas atrasadas.
- Os favoritos: o repositório com SwiftData, inclusive reabrindo o banco, e a ViewModel.
- O offline: o arquivo da lista e quando ela é salva ou mostrada.
- A navegação: o Coordinator empilha o detalhe e cada aba tem o seu caminho.

Os testes de UI usam XCUITest, visto que o Swift Testing não faz testes de UI. São poucos fluxos: abrir o detalhe, favoritar, remover um favorito, buscar sem resultado, tentar de novo depois de um erro, filtrar por status e abrir sem conexão.

Também tem a auditoria de acessibilidade do sistema (`performAccessibilityAudit()`) na lista, no detalhe e nos favoritos vazios. Ela apontou contraste baixo nos valores do detalhe, que eu corrigi. Eu ignoro só dois avisos de componentes nativos: o texto cortado no campo de busca e o Dynamic Type nos textos do `ContentUnavailableView`.

Eles não acessam a rede. Ao abrir com o argumento `-ui-testing`, o app usa um repositório falso, um banco em memória e um cache temporário. Esse código só existe no build de Debug.

Além disso, as telas eu conferi manualmente no simulador, porém não todos os estados de erro. O offline eu também testei em um iPhone 11, sem rede.

## Suposições

- A busca por nome é feita no servidor, ignorando espaços no começo e no fim.
- Nomes, espécie, tipo e lugares aparecem em inglês, como a API envia.
- Os favoritos ficam só no aparelho, sem sincronização, na ordem em que foram adicionados.

## Limitações e o que eu faria com mais tempo

- Hoje é um único target, então a separação entre as camadas é só por convenção. Com mais tempo, eu dividiria em pacotes do Swift Package Manager.
- Os testes com VoiceOver foram feitos antes da mudança para Coordinators, que trocou a linha da lista por um botão. Falta repetir.
- Em acessibilidade, eu conferi o texto ampliado no simulador. Com o VoiceOver, eu testei no iPhone 11 o detalhe e os favoritos vazios. A lista de favoritos e a remoção eu testei sem ele, e ainda falta passar com ele pela lista, pela busca e pelo filtro.
- Não tem CI. Com mais tempo, eu rodaria os testes a cada PR.
- Os testes de UI não cobrem a paginação nem a persistência depois de reabrir o app.
- Os favoritos não se atualizam se os dados mudarem na API. Eu buscaria os dados de novo ao abrir o detalhe, e o repositório já tem o `character(id:)` para isso.
