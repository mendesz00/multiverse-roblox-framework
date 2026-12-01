# Primeiro projeto com o Multiverse

1. Acesse [Actions](https://github.com/mendesz00/multiverse-roblox-framework/actions) e baixe o artefato framework-build da execução aprovada mais recente.
2. Extraia o ZIP. Abra demo.rbxlx no Roblox Studio em um projeto separado.
3. Clique em Play, aproxime-se do alvo de treinamento e use a interação Strike. Consulte [o roteiro de validação](DEMO.md).
4. Para integrar apenas a biblioteca, importe framework.rbxmx em ServerScriptService. O ModuleScript deve se chamar MultiverseFramework.

Exemplo de código em um Script do servidor:

```lua
local F = require(game:GetService("ServerScriptService").MultiverseFramework)
local limite = F.RateLimiter.new(5,2)
local intervalo = F.Cooldown.new(0.8)
-- Em um evento do servidor, use o Player recebido do Roblox:
-- if not limite:allow(player.UserId) then return end
-- if not intervalo:tryAcquire(player.UserId) then return end
local dano = F.Combat.damage(100,100)
assert(dano == 50)
```

Valide permissões, distância, propriedade e demais regras no servidor. Nunca confie nos valores de dano enviados pelo cliente. Os módulos não substituem um sistema de segurança completo.

Quer contribuir? Abra uma issue com reprodução mínima ou escolha uma tarefa existente. São bem-vindas correções, testes e documentação. A licença é MIT.
