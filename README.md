# Pen Drive de Reparo v2 — Kit Completo de Diagnóstico e Correção (Windows)

Kit montado pelo Quati para o Marcelo: um pen drive capaz de diagnosticar e corrigir praticamente todos os problemas comuns de um PC Windows. Menu único, diagnóstico primeiro, correção com confirmação e ponto de restauração antes dos reparos grandes.

## Como usar

1. Copie a pasta pendrive-reparo para o pen drive (e para o PC, se quiser).
2. Rode scripts\0-menu.bat como Administrador e escolha a opção.
3. Sem tempo para pensar? Opção 8 — Reparo Completo Automático: cria ponto de restauração, diagnostica tudo, roda antivírus rápido, reseta rede/Windows Update e repara o sistema (DISM + SFC + disco), gerando relatório.

## Como montar o pen drive bootável (no seu PC, ~15 min)

1. Pen drive de 32 GB ou mais (será formatado).
2. Ventoy (https://www.ventoy.net) → Install no pen drive.
3. Copie as ISOs: Windows 10/11 (oficial Microsoft), Hiren's BootCD PE, MemTest86, Ubuntu live.
4. Copie esta pasta inteira para a raiz do pen drive.

## Catálogo de problemas — e como o kit resolve

1. Tela azul (BSOD) — driver, RAM, disco → Script 2 lê minidumps e BugCheck; MemTest86 testa a RAM; script 4 repara o sistema
2. IP duplicado — dois aparelhos com o mesmo IP → Script 3 detecta (evento 4199 + MAC), renova via DHCP e reseta a pilha
3. Sem internet (rede OK) — proxy/DNS/Winsock → Script 3 desliga proxy, limpa DNS, reseta Winsock/TCP-IP e o adaptador
4. Site específico não abre — arquivo hosts adulterado → Script 3 mostra o hosts
5. Wi-Fi cai toda hora — driver/energia → Script 3 reinicia o adaptador
6. Windows não atualiza — componentes do WU corrompidos → Script 5 reseta com ponto de restauração
7. PC muito lento — inicialização pesada, disco cheio → Script 6
8. Disco cheio — temporários/downloads → Script 6 mostra maiores pastas e limpa o seguro
9. Sistema corrompido — arquivos danificados → Script 4: DISM + SFC
10. Disco com defeito — setores ruins/SSD → Diagnóstico SMART + CHKDSK; saúde ruim = backup já (Hiren's)
11. RAM com defeito — telas azuis variadas → Diagnóstico (MemoryDiagnostics/WHEA) + MemTest86
12. Superaquecimento — desliga jogando/editando → Kernel-Power 41 no diagnóstico; limpeza física + pasta térmica
13. Desliga do nada — fonte/energia ou calor → Evento 41 no relatório
14. Driver faltando/quebrado → Diagnóstico lista dispositivos com erro
15. Vírus/malware → Script 8 roda o Defender; Hiren's faz varredura offline
16. Impressora não imprime — spooler travado → Script 7 limpa a fila e reinicia o spooler
17. Sem som → Script 7 reinicia o serviço de áudio
18. Hora errada — quebra HTTPS/login → Script 7 força sincronização (w32time)
19. Loja do Windows quebrada → Script 7 roda o wsreset
20. Windows não liga — boot pelo pen drive → Instalador do Windows → Reparar inicialização
21. Esqueci a senha/perfil corrompido → Hiren's BootCD PE
22. Arquivos apagados → Hiren's (Recuva) — pare de usar o disco até recuperar
23. Boot lento → Script 6 (startup); SSD é o upgrade definitivo
24. Programas travando → Script 4 (SFC/DISM) + relatório de erros

## Os scripts

- 0-menu.bat — Menu principal
- 1-diagnostico-completo.ps1 — Relatório completo em 9 arquivos
- 2-tela-azul-analise.ps1 — Minidumps, BugCheck, Kernel-Power 41, drivers recentes
- 3-reparar-rede.ps1 — IP duplicado, DHCP, DNS, Winsock, TCP/IP, proxy, hosts, adaptador
- 4-reparar-sistema.bat — DISM + SFC + CHKDSK
- 5-reparar-windows-update.ps1 — Reset do Windows Update com ponto de restauração
- 6-limpeza-e-lentidao.ps1 — Startup, maiores pastas, limpeza de temporários
- 7-impressora-audio-loja.ps1 — Spooler/fila, áudio, relógio, cache da Loja
- 8-reparo-completo.ps1 — Automático: restauração → diagnóstico → Defender → rede → DISM/SFC → disco → relatório

## Regras de segurança do kit

- Diagnóstico primeiro; alterações só com confirmação (S/N) e ponto de restauração antes dos reparos grandes.
- Reset de Windows Update renomeia as pastas antigas (.bak) em vez de apagar.
- Nada apaga arquivos do usuário.
- Ferramenta de técnico: usar nas suas máquinas e em clientes com autorização.

---
NEXUS DIGITAL SYSTEMS — contato: WhatsApp +55 61 99552-3093.
