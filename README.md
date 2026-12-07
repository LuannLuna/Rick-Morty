# Rick & Morty Explorer

Olá! Este é um app iOS que lista e mostra os detalhes dos personagens de *Rick and Morty*, usando a [Rick and Morty API](https://rickandmortyapi.com/documentation) (REST).

> Ainda está em desenvolvimento. Por enquanto eu tenho a lista de personagens com paginação. Busca, detalhe e favoritos ainda faltam.

## Como rodar

Você vai precisar do Xcode 27 e de um iPhone (ou simulador) com iOS 27. Não tem nenhuma dependência externa.

1. Abra o `RickandMorty/RickandMorty.xcodeproj`.
2. Selecione o scheme `RickandMorty` e um simulador de iPhone com iOS 27.
3. Rode com `⌘R` e execute os testes com `⌘U`.

## Decisões

- **SwiftUI e MVVM.** Eu sei que o enunciado prefere MVVM-C. Porém, o app tem poucos fluxos e uma navegação linear, então, por enquanto, o Coordinator seria uma camada a mais sem ganho. Para a navegação eu uso `NavigationStack`.
- **iOS 27 como versão mínima.** É um projeto novo, sem usuários em versões antigas. Assim eu posso usar o cache nativo do `AsyncImage`, sem precisar de uma biblioteca de imagens.
- **Swift 6.** O compilador ajuda a verificar a segurança de concorrência, e o isolamento padrão é o `MainActor`.
- **REST**, como o enunciado indica.
- **Nenhuma biblioteca externa**, visto que a própria plataforma já cobre o que o app precisa.

## Dados e concorrência

- As telas vão depender só do protocolo `CharacterRepository`. A implementação usa `URLSession` com async/await.
- A requisição e o decode rodam fora do `MainActor` (`@concurrent`), então a UI não trava.
- Os erros são tipados (`CharacterError`): sem conexão, não encontrado, erro do servidor, resposta inválida e cancelado.
- Quando a busca não encontra nada, a API responde 404. Eu trato como lista vazia, não como erro.
- A API manda um cache de 90 dias, então eu ignoro o cache local nas requisições. Assim o "tentar novamente" e a atualização trazem dados novos.
- Os testes usam um `URLProtocol` falso, sem acessar a rede.

## Lista e estados

- A ViewModel é `@Observable` e roda no `MainActor`. O estado da tela é um enum (carregando, lista, vazio ou erro), então não existem combinações contraditórias.
- A próxima página começa a carregar quando faltam 5 itens. Se falhar, a lista continua na tela e aparece o botão para tentar de novo.
- Se eu atualizar a lista enquanto uma página ainda está carregando, a resposta antiga é descartada.
- O servidor limita muitas requisições seguidas (erro 429), principalmente de imagens. Então a imagem tenta de novo sozinha, com um intervalo cada vez maior.

## Organização

Eu vou criando as pastas conforme elas ganham código:

- `App`: entrada do app e composição.
- `Domain`: modelos e protocolos.
- `Data`: API e persistência.
- `Features`: telas e ViewModels.
- `Shared`: componentes.

## Suposições

- A busca por nome vai ser feita no servidor.
- Os favoritos ficam só no aparelho, sem sincronização.

## Limitações e o que eu faria com mais tempo

- Com um scroll muito rápido, o limite do servidor pode fazer uma página falhar e é preciso tocar em "Tentar novamente". Com mais tempo, eu trataria o 429 com uma nova tentativa automática.
- Hoje é um único target, então a separação entre as camadas é só por convenção. Com mais tempo, eu dividiria em pacotes do Swift Package Manager.
