.686
.model flat, stdcall
option casemap :none

include \masm32\include\windows.inc
include \masm32\include\kernel32.inc
include \masm32\include\masm32.inc
include \masm32\include\msvcrt.inc
includelib \masm32\lib\kernel32.lib
includelib \masm32\lib\masm32.lib
includelib \masm32\lib\msvcrt.lib
include \masm32\macros\macros.asm


.data
inputString db 50 dup(0)
entradaX db 8 dup(?)
coordenadaX dd 0
entradaY db 8 dup(?)
coordenadaY dd 0
entradaLargura db 8 dup(?)
largura dd 0
entradaAltura db 8 dup(?)
altura dd 0
yMaisAltura dd 0
contadorAltura dd 0
NomeDeSaida db 50 dup(0)
inputHandle dd 0;
console_count dd 0;
larguraImagem dd 0
filehandle dd 0
outputHandle dd 0 ; Handle para o arquivo de saída
bytesread dd 3
byteswritten dd 0 ; Número de bytes escritos pelo WriteFile
bufferCabecalho db 32 dup(?)
bufferLargura db 4 dup(?)
bufferImagem db 6480 dup(?)


.code
;
censurador:
    push ebp
    mov ebp, esp
    ;sub esp, 8

    ;ponteiro da variavel contadorLargura
    mov DWORD PTR [ebp-4], 0

    ;ponteiro da variavel xMaisLargura
    mov eax, DWORD PTR [ebp+12]
    add eax, DWORD PTR [ebp+8]
    mov DWORD PTR [ebp-8], eax

    mov esi, DWORD PTR [ebp+16]; Armazenar apontador da string em esi
loopCensura:
    mov eax,  DWORD PTR [ebp+12]
    cmp DWORD PTR [ebp-4], eax
    jb proximoPixel

    mov eax, DWORD PTR [ebp-8]
    cmp DWORD PTR [ebp-4], eax
    ja terminaCensurador

    xor al, al
    mov [esi], al
    inc esi
    mov [esi], al
    inc esi
    mov [esi], al
    inc esi
    add DWORD PTR [ebp-4], 1
    jmp loopCensura

proximoPixel:
    add esi, 3
    add DWORD PTR [ebp-4], 1
    jmp loopCensura

terminaCensurador:
    mov esp, ebp
    pop ebp
    ret 12


start:
    invoke GetStdHandle, STD_INPUT_HANDLE
    mov inputHandle, eax

    invoke ReadConsole, inputHandle, addr inputString, sizeof inputString, addr console_count, NULL

    invoke ReadConsole, inputHandle, addr entradaX, sizeof entradaX, addr console_count, NULL

    invoke ReadConsole, inputHandle, addr entradaY, sizeof entradaY, addr console_count, NULL

    invoke ReadConsole, inputHandle, addr entradaLargura, sizeof entradaLargura, addr console_count, NULL

    invoke ReadConsole, inputHandle, addr entradaAltura, sizeof entradaAltura, addr console_count, NULL

    invoke ReadConsole, inputHandle, addr NomeDeSaida, sizeof NomeDeSaida, addr console_count, NULL


;Limpeza das strings recebidas do console:

   mov esi, offset inputString; Armazenar apontador da string em esi
proximoArquivo:
    mov al, [esi] ; Mover caractere atual para al
    inc esi ; Apontar para o proximo caractere
    cmp al, 13 ; Verificar se eh o caractere ASCII CR - FINALIZAR
    jne proximoArquivo
    dec esi ; Apontar para caractere anterior
    xor al, al ; ASCII 0
    mov [esi], al ; Inserir ASCII 0 no lugar do ASCII CR

   mov esi, offset entradaX; Armazenar apontador da string em esi
proximoX:
    mov al, [esi] ; Mover caractere atual para al
    inc esi ; Apontar para o proximo caractere
    cmp al, 13 ; Verificar se eh o caractere ASCII CR - FINALIZAR
    jne proximoX
    dec esi ; Apontar para caractere anterior
    xor al, al ; ASCII 0
    mov [esi], al ; Inserir ASCII 0 no lugar do ASCII CR

   mov esi, offset entradaY; Armazenar apontador da string em esi
proximoY:
    mov al, [esi] ; Mover caractere atual para al
    inc esi ; Apontar para o proximo caractere
    cmp al, 13 ; Verificar se eh o caractere ASCII CR - FINALIZAR
    jne proximoY
    dec esi ; Apontar para caractere anterior
    xor al, al ; ASCII 0
    mov [esi], al ; Inserir ASCII 0 no lugar do ASCII CR

   mov esi, offset entradaLargura; Armazenar apontador da string em esi
proximoLargura:
    mov al, [esi] ; Mover caractere atual para al
    inc esi ; Apontar para o proximo caractere
    cmp al, 13 ; Verificar se eh o caractere ASCII CR - FINALIZAR
    jne proximoLargura
    dec esi ; Apontar para caractere anterior
    xor al, al ; ASCII 0
    mov [esi], al ; Inserir ASCII 0 no lugar do ASCII CR

   mov esi, offset entradaAltura; Armazenar apontador da string em esi
proximoAltura:
    mov al, [esi] ; Mover caractere atual para al
    inc esi ; Apontar para o proximo caractere
    cmp al, 13 ; Verificar se eh o caractere ASCII CR - FINALIZAR
    jne proximoAltura
    dec esi ; Apontar para caractere anterior
    xor al, al ; ASCII 0
    mov [esi], al ; Inserir ASCII 0 no lugar do ASCII CR

   mov esi, offset NomeDeSaida; Armazenar apontador da string em esi
proximoSaida:
    mov al, [esi] ; Mover caractere atual para al
    inc esi ; Apontar para o proximo caractere
    cmp al, 13 ; Verificar se eh o caractere ASCII CR - FINALIZAR
    jne proximoSaida
    dec esi ; Apontar para caractere anterior
    xor al, al ; ASCII 0
    mov [esi], al ; Inserir ASCII 0 no lugar do ASCII CR


    invoke atodw, addr entradaX
    mov coordenadaX, eax

    invoke atodw, addr entradaY
    mov coordenadaY, eax

    invoke atodw, addr entradaLargura
    mov largura, eax
    mov eax, 3
    mul largura
    mov largura, eax

    invoke atodw, addr entradaAltura
    mov altura, eax
    add eax, coordenadaY
    mov yMaisAltura, eax


    invoke CreateFileA ,addr inputString ,GENERIC_READ ,0 ,NULL ,OPEN_EXISTING ,FILE_ATTRIBUTE_NORMAL ,NULL 
	mov filehandle,eax 

	cmp eax ,INVALID_HANDLE_VALUE 
	jne _fileFound 

	invoke GetLastError 
	cmp eax ,ERROR_FILE_NOT_FOUND 
	je _fileNotFound 

_fileFound:
	printf ("Achou o arquivo\n")
	
	; Cria o arquivo de saída antes do loop de leitura/escrita.
	invoke CreateFileA ,addr NomeDeSaida ,GENERIC_WRITE ,0 ,NULL ,CREATE_ALWAYS ,FILE_ATTRIBUTE_NORMAL,NULL 
	mov outputHandle,eax 

    ; Lê o cabeçalho do arquivo para o buffer
    invoke ReadFile,filehandle ,addr bufferCabecalho , 18 ,addr bytesread ,NULL
    invoke WriteFile,outputHandle ,addr bufferCabecalho,18 ,addr byteswritten,NULL

    invoke ReadFile,filehandle ,addr bufferLargura , 4 ,addr bytesread ,NULL
    invoke WriteFile,outputHandle ,addr bufferLargura,4 ,addr byteswritten,NULL
    invoke atodw, addr bufferLargura
    mov larguraImagem, eax
    printf("Largura da imagem = %d\n", larguraImagem)
    mov eax, 3
    mul larguraImagem
    mov larguraImagem, eax
    printf("Largura da imagem x 3 = %d\n", larguraImagem)

    invoke ReadFile,filehandle ,addr bufferCabecalho , 32 ,addr bytesread ,NULL
    invoke WriteFile,outputHandle ,addr bufferCabecalho,32 ,addr byteswritten,NULL


readLoop:
	
	invoke ReadFile,filehandle ,addr bufferImagem , larguraImagem, addr bytesread ,NULL
	
	cmp bytesread ,0 ; Se bytesread é zero então não há mais dados para ler e podemos sair do loop.
	je exitReadLoop

     mov eax, coordenadaY
     cmp contadorAltura, eax
     jb escreveSaida

     mov eax, yMaisAltura
     cmp contadorAltura, eax
     ja escreveSaida

     push offset bufferImagem
     push coordenadaX
     push largura
     call censurador

escreveSaida:
	; Escreve a linha da imagem lida no arquivo de saída.
	invoke WriteFile,outputHandle ,offset bufferImagem, larguraImagem, addr byteswritten,NULL 
	
	inc contadorAltura
     jmp readLoop ; Volta para o início do loop para ler a próxima linha.

exitReadLoop:
	
	invoke CloseHandle,filehandle ; Fecha o handle do arquivo de entrada
     invoke CloseHandle,outputHandle
	printf ("fechou o arquivo\n") 

	
exit: 
   invoke ExitProcess, 0

_fileNotFound:
	printf ("N achou o arquivo\n")
     invoke ExitProcess, 0

end start