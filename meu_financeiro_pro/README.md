# Meu Financeiro PRO — projeto inicial organizado

Este pacote organiza o código-fonte recebido em uma única raiz Flutter.

## Conteúdo
- `lib/`: aplicativo Flutter, navegação, Central Financeira demonstrativa e estrutura inicial de pagamentos.
- `test/`: quatro testes de interface para navegação em celular e tela larga.
- `database/`: esquema SQL inicial para dados de Open Finance.

## Situação real
Este é um ponto de partida de desenvolvimento, não um aplicativo pronto para produção. A Home e a Central Financeira usam dados fictícios; pagamentos, conexão bancária, autenticação e sincronização ainda não estão integrados a serviços reais. O SQL precisa de políticas RLS, revisão e validação antes de uso.

## Preparação em ambiente com Flutter instalado
1. Abra esta pasta como projeto no VS Code ou em outro ambiente Flutter.
2. Execute `flutter pub get`.
3. Para gerar as pastas nativas padrão (Android, iOS, Web, Windows, macOS e Linux), execute `flutter create .` na raiz do projeto, revisando as opções antes de sobrescrever qualquer arquivo.
4. Execute `flutter analyze` e `flutter test`.

## Próximas tarefas técnicas
- Gerar e validar os diretórios de plataforma Flutter.
- Ampliar a cobertura dos testes e manter a análise estática sem avisos.
- Implementar persistência, autenticação e autorização por usuário.
- Adicionar RLS e constraints idempotentes no banco.
- Implementar integrações bancárias e pagamentos somente por provedores autorizados.

Não coloque senhas, chaves de API, tokens bancários ou segredos neste repositório.
