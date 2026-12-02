# Multiverse Developer Ecosystem — preview

One local entry point, five products, no automatic network access or project publication.

## Get started

Download the multiverse-developer-bundle artifact from a successful GitHub Actions run. Extract the outer artifact wrapper. Compare the SHA256SUMS.txt digest with the inner ZIP. Review the source, then extract the inner ZIP into a fresh directory. From there use Python 3.10+:

```sh
python multiverse.py doctor
python multiverse.py catalog
python multiverse.py project list
python multiverse.py skill factories
python multiverse.py pack --help
```

Generate an isolated prototype outside the toolkit:
```sh
python multiverse.py project new --preset raid --name "Training Raid" --output ../training-raid
```

Plan selected Claude Code or Codex skill installation into an existing project outside the toolkit:
```sh
python multiverse.py install-skills --project ../training-raid --agent codex --factory combat --factory raid
```

Review the planned folders and source. Only after approval, repeat with --apply. Use --agent claude for Claude Code. The command copies the meta-skill and selected factory folders; the meta-skill includes the full internal reference library. It refuses all existing destination skill directories, does not merge or overwrite, and does not change agent settings. Restart or refresh the agent and evaluate actual activation. A filesystem error can leave newly created partial folders; inspect before retrying. Remove only the known copied folders if you decide to roll back.

For the read-only MCP server, see tools/mcp-server/README.md. For the Studio Inspector, see tools/studio-plugin/README.md. Prebuilt artifacts live under builds/ in the unified ZIP. The bundle manifest detects corruption relative to the manifest, not authenticity of an untrusted replacement. Verify from a trusted CI run.

## Português

A CLI central permite diagnosticar ferramentas disponíveis, consultar o catálogo, criar protótipos e instalar uma seleção de skills mediante autorização explícita. Por padrão a instalação é apenas um plano. Use --apply depois de revisar. Nunca gere um protótipo sobre um jogo existente. O servidor MCP é local e somente leitura. Os cinco produtos são previews: testes reais no Studio e nos agentes ainda são necessários.
