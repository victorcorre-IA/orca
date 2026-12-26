# Orca Personal

Fork para macOS arm64 de [stablyai/orca](https://github.com/stablyai/orca). Licença MIT na raiz.
Use Node 24, pnpm via Corepack, Rust, ferramentas de linha de comando do Xcode e gh autenticado.
Em clones novos configure `git remote add upstream https://github.com/stablyai/orca.git`.

- `pnpm personal:check` compara a última versão estável com a branch local.
- `pnpm personal:dev` inicia o modo de desenvolvimento.
- `pnpm personal:build` compila e verifica a assinatura local.
- `pnpm personal:install` instala em ~/Applications com o app fechado.
- `pnpm personal:update` valida a atualização, envia a main e instala localmente. Resolva conflitos em branch separada antes de repetir.
- `pnpm personal:rollback` recupera o app e o perfil anteriores, preservando a cópia substituída em ~/Library/Application Support/Orca Personal Backups. Não reverte repositórios Git.

O perfil é separado. Logins das ferramentas locais continuam sob controle dos CLIs.
O fluxo diário consulta as versões às 07h17 de Recife. Revise as mudanças antes da atualização local.
Não publique dados pessoais, configurações locais, credenciais ou capturas de sessões reais.
