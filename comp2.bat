@echo off
cd /d "%~dp0"
set MSYSTEM=MINGW64
set CHERE_INVOKING=1
C:\msys64\usr\bin\bash.exe -lc "nasm -f bin boot.asm -o boot.bin && nasm -f bin kernel.asm -o kernel.bin && cat boot.bin kernel.bin > os.img && qemu-system-x86_64 -drive format=raw,file=os.img"
pause