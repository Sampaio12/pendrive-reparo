@echo off
REM Reparo do Windows: DISM (imagem), SFC (arquivos do sistema) e CHKDSK (disco).
REM Botao direito -> Executar como administrador.
echo === 1/3 DISM - repara a imagem do Windows ===
DISM /Online /Cleanup-Image /RestoreHealth
echo.
echo === 2/3 SFC - verifica e repara arquivos do sistema ===
sfc /scannow
echo.
echo === 3/3 CHKDSK - verifica o disco C: (somente leitura) ===
chkdsk C:
echo.
echo Se o CHKDSK encontrou erros, rode:  chkdsk C: /f   e aceite agendar para a proxima reinicializacao.
echo Reparo concluido. Reinicie o computador.
pause
