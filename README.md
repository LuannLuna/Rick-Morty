# Rick & Morty Explorer

Olá! Este é um app iOS que lista e mostra os detalhes dos personagens de *Rick and Morty*, usando a [Rick and Morty API](https://rickandmortyapi.com/documentation) (REST).

> Ainda está em desenvolvimento. Por enquanto eu tenho só a base do projeto, com as duas abas vazias.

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

- Hoje é um único target, então a separação entre as camadas é só por convenção. Com mais tempo, eu dividiria em pacotes do Swift Package Manager.
