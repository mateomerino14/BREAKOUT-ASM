;Codigo Fuente: Videojuego Breakout

.model small

.stack 100h

.data 
    
    ;Variables de la Pelota:
    
    xPos dw 96h
    yPos dw 96h
    diametro dw 04h
    colorBola db 0Bh
    velocidadX dw 5                ;Velocidad de movimiento de la pelota (entre 6 y 12 es estable).
    velocidadY dw 5
    
    ;Variables de Plataforma:
    
    xPosP dw 137
    yPosP dw 170
    colorPlataforma db 0Ah
    largo dw 28h
    grosor dw 06h
    velocidadPlataforma dw 5
    
    ;Variables de Animacion:
    
    tiempoAct db 00h
    
    ;Variables de Pantalla:
    
    ;ancho dw 140h                 ;Resolucion de pantalla definida como 320 x 200 pixeles.
    ancho dw 13Bh                  ;No se pone exactamente 320 en X para evitar desbordamiento en pantalla.
    alto dw 0C8h
    backColor db 08h
    
    perdedor db 'HAS PERDIDO :($'
    ganador db 'HAS GANADO :)$'
    it db 0
    finalizado db 0
                     
    ;Variables de Bloques:                 
                     
    xPosB dw 16 dup(0)
    yPosB dw 8 dup(0)
    largoBloque dw 12h
    grosorBloque dw 06h
    colorBloque db 0Eh
    xPosBAct dw 0
    yPosBAct dw 0
    activados dw 128 dup(1) 
    
    ;Variables de Punjaje:
    bloquesRotos db 0
    puntuacionU db '0', '$'
    puntuacionD db '0', '$'
    puntuacionC db '0', '$'
    score db 0

.code

    dibujarBola proc near
        
        mov cx, [xPos]
        mov dx, [yPos]
        
        dibujarAncho:   
            mov ah, 0Ch
            mov al, [colorBola]
            mov bh, 00h
            int 10h
              
            add cx, 1
            mov ax, cx
            sub ax, [xPos]
            
            cmp ax, [diametro]
            jl dibujarAncho
            jmp dibujarAlto
            
        dibujarAlto:
            mov cx, [xPos]
            
            add dx, 1
            mov ax, dx
            sub ax, [yPos]
            
            cmp ax, [diametro]
            jne dibujarAncho             
            
        ret
        
    dibujarBola endp
    
    dibujarPlataforma proc near
        
        mov cx, [xPosP]
        mov dx, [yPosP]
        
        dibujarAnchoP:
            mov ah, 0Ch
            mov al, [colorPlataforma]
            mov bh, 00h
            int 10h
            
            add cx, 1
            mov ax, cx
            sub ax, [xPosP]
            
            cmp ax, [largo]
            jl dibujarAnchoP
            jmp dibujarAltoP
            
        dibujarAltoP:
            mov cx, [xPosP]
            
            add dx, 1
            mov ax, dx
            sub ax, [yPosP]
            
            cmp ax, [grosor]
            jl dibujarAnchoP
            jmp finPlataforma
            
        finPlataforma:
        
        ret
        
    dibujarPlataforma endp 
    
    moverPlataforma proc far 
 
        mov ax, 0
        
        in al, 60h
            
        cmp al, 1Ch
        je desactivar
            
        cmp al, 1Eh
        je moverIzquierda
        
        cmp al, 20h
        je moverDerecha
        
        jmp desactivar
        
        moverIzquierda: 
            cmp [xPosP], 5
            jle desactivar
        
            mov colorPlataforma, 08h
            
            call dibujarPlataforma
            
            mov bx, [velocidadPlataforma]
            sub [xPosP], bx
            mov colorPlataforma, 0Ah 
            
            call dibujarPlataforma 
            
            jmp desactivar  
        
        moverDerecha:
            mov ax, [ancho]
            sub ax, [largo]
            
            cmp [xPosP], ax
            jge desactivar
        
            mov colorPlataforma, 08h
            
            call dibujarPlataforma
            
            mov bx, [velocidadPlataforma]
            add [xPosP], bx
            mov colorPlataforma, 0Ah
            
            call dibujarPlataforma
            
            jmp desactivar 
            
        desactivar: 
                    
        ret
        
    moverPlataforma endp
    
    posicionesBloques proc near
        
        mov si, offset xPosB
        mov di, offset yPosB
         
        mov ax, 0                    ;Contador de posiciones en X.
        mov bx, 0                    ;Contador de posiciones en Y.
        mov cx, 16
        
        inicializarPosX:
            add ax, 1
            
            mov [si], ax
            add si, 2
            
            add ax, [largoBloque]
            add ax, 1
            
            loop inicializarPosX
                   
        add cx, 8      
               
        inicializarPosY:
            add bx, 1
            
            mov [di], bx
            add di, 2
            
            add bx, [grosorBloque]
            add bx, 1
            
            loop inicializarPosY   
    
        ret
        
    posicionesBloques endp
    
    dibujarBloques proc near
        
        ;call posicionesBloques
        
        mov si, offset xPosB
        mov di, offset yPosB
        mov bp, offset activados
        
        mov bx, 0
        
        asignarPosicionBloque:  
            mov cx, [si]
            mov dx, [di]
            mov ax, [bp] 
            
            cmp ax, 0
            je borrar
            jmp colorAltura
            
        colorAltura:
            cmp dx, 16
            jl asignarRojo
            
            cmp dx, 32
            jl asignarNaranja
            
            cmp dx, 48
            jl asignarVerde
            
            cmp dx, 128
            jl asignarAmarillo
            
        asignarRojo:
            mov colorBloque, 04h
            
            jmp dibujarAnchoB
            
        asignarNaranja:
            mov colorBloque, 0Ch
            
            jmp dibujarAnchoB
            
        asignarVerde:
            mov colorBloque, 02h
            
            jmp dibujarAnchoB
            
        asignarAmarillo:
            mov colorBloque, 0Eh
            
            jmp dibujarAnchoB
            
        borrar:
            mov al, [backColor]
            mov colorBloque, al
            
            jmp dibujarAnchoB 
            
        intermedioB:
            jmp asignarPosicionBloque
        
        dibujarAnchoB:
            mov ah, 0Ch
            mov al, [colorBloque]
            mov bh, 00h
            int 10h
            
            add cx, 1
            mov ax, cx
            sub ax, [si]
            
            cmp ax, [largoBloque]
            jl dibujarAnchoB
            jmp dibujarAltoB
        
        dibujarAltoB:
            mov cx, [si]
            
            add dx, 1
            mov ax, dx
            sub ax, [di]
            
            cmp ax, [grosorBloque]
            jl dibujarAnchoB 
            
            add bx, 1
            add bp, 2
            
            add si, 2
            
            cmp bx, 16
            jl intermedioB
            je siguienteFilaBloques
            
            cmp bx, 32
            jl intermedioB
            je siguienteFilaBloques
                      
            cmp bx, 48
            jl intermedioB
            je siguienteFilaBloques
            
            cmp bx, 64
            jl intermedioB
            je siguienteFilaBloques
            
            cmp bx, 80
            jl intermedioB
            je siguienteFilaBloques
            
            cmp bx, 96
            jl intermedioB
            je siguienteFilaBloques
            
            cmp bx, 112
            jl intermedioB
            je siguienteFilaBloques
            
            cmp bx, 128                  ;He usado bx porque el contador debe llegar a 128 y con bl solo
            jnb fin                      ;se reconoce hasta 127.
            jmp intermedioB
            
        siguienteFilaBloques:
            sub si, 32
            add di, 2
            
            jmp asignarPosicionBloque 
            
        fin:        
        ret
        
    dibujarBloques endp
    
    limpiarPantalla proc near
        
        mov ax, 0600h
        mov bh, 08h
        mov cx, 0000h
        mov dx, 184Fh
        int 10h
        
        ret
        
    limpiarPantalla endp
    
    imprimir proc far
        call puntosASCII
        
        imprimirCentenas:
            mov si, offset puntuacionC 
            mov cx, 1
        
            mov ah, 02h
            mov bh, 0
            mov dh, 23
            mov dl, 36
            int 10h
        
            mov ah, 0Eh
            mov al, [si]
            mov bh, 0
            mov bl, 0Fh
            int 10h
            
            sub cx, 1
            
            cmp cx, 0
            je imprimirDecenas
            jmp imprimirCentenas
            
        imprimirDecenas:
            mov si, offset puntuacionD
            mov cx, 1
            
            mov ah, 02h
            mov bh, 0
            mov dh, 23
            mov dl, 37
            int 10h
            
            mov ah, 0Eh
            mov al, [si]
            mov bh, 0
            mov bl, 0Fh
            int 10h
            
            sub cx, 1
            
            cmp cx, 0
            je imprimirUnidades
            jmp imprimirDecenas
            
        imprimirUnidades:
            mov si, offset puntuacionU
            mov cx, 1
            
            mov ah, 02h
            mov bh, 0
            mov dh, 23
            mov dl, 38
            int 10h
            
            mov ah, 0Eh
            mov al, [si]
            mov bh, 0
            mov bl, 0Fh
            int 10h
            
            sub cx, 1
            
            cmp cx, 0
            je finImprimir 
            jmp imprimirUnidades
        
        finImprimir:
            
        ret
        
    imprimir endp
    
    puntosASCII proc near
        
        xor ax, ax
        xor bx, bx
        
        mov al, [score]
        mov bl, 10
        
        div bl
        
        xchg ah, al
        
        add al, 30h
        
        mov [puntuacionU], al
        
        mov al, 0
        xchg al, ah
        
        div bl
        
        xchg ah, al
        
        add al, 30h
        
        mov [puntuacionD], al
        
        mov al, 0
        xchg al, ah 
                   
        add al, 30h
        
        mov [puntuacionC], al
        
        xor ax, ax
        xor bx, bx           
                   
        ret
        
    puntosASCII endp
    
    main proc far
         
        mov ax, @data
        mov ds, ax
        
        mov ah, 00h
        mov al, 13h
        int 10h
        
        mov ah, 0Bh
        mov bh, 00h
        mov bl, 00h
        int 10h
        
        call posicionesBloques
        
        buclePrincipal:
            call limpiarPantalla
            
            cmp finalizado, 0
            je dibujarMarcador
            jmp buclePrincipal
            
        ;call dibujarPlataforma 
        
        background:
            mov cx, 64000
            mov al, [backColor] 
            mov di, 0A000h
            mov es, di
            mov di, 0
            
            jmp pintar 
            
        pintar:
            stosb
            loop pintar
            
        dibujarMarcador:           
            call imprimir
        
        call dibujarPlataforma        
                
        animar:
            mov ah, 2Ch            ;Instrucciones para obtener el tiempo en pantalla.
            int 21h                ;Se almacenan las milesimas de segundo en el registro dl.
            
            cmp dl, [tiempoAct]    ;Condicion del if:
            je animar              ;Si mseg actuales == tiempo actual, recalcular las mseg en tiempo.
                                   
            mov tiempoAct, dl      ;Si mseg actuales != tiempo actual, actualizar variable tiempo actual  
                                   ;y ejecutar otras acciones.
                                   
            cmp bloquesRotos, 128
            je intermedioJuegoGanado
                                   
            call dibujarBloques
            
            call moverPlataforma
                                   
            mov bx, [velocidadX]                                              
            add [xPos], bx 
            mov bx, [velocidadY]
            add [yPos], bx
            mov colorBola, 0Bh
            
            mov ax, [ancho]           
            
            cmp [xPos], 0
            jl reboteHor
            
            cmp [xPos], ax
            jg reboteHor  
            
            mov cx, [alto]
            
            cmp [yPos], 0
            jl reboteVert
            
            cmp [yPos], cx
            jg juegoPerdido
            
            jmp colisionBloques
            
            jmp colisionPlataforma 
            
        intermedioJuegoGanado:
            jmp juegoGanado 
            
        continuar:
            call dibujarBola 
            
            mov bx, [velocidadX]                
            sub [xPos], bx
            mov bx, [velocidadY]
            sub [yPos], bx
            mov colorBola, 08h
            
            call dibujarBola 
            
            mov bx, [velocidadX]
            add [xPos], bx
            mov bx, [velocidadY]
            add [yPos], bx      
            
            jmp animar 
            
        reboteVert:
            mov bx, [velocidadX]
            sub [xPos], bx
            mov bx, [velocidadY]
            sub [yPos], bx
            mov colorBola, 08h
            
            call dibujarBola
            
            jmp invertirVelocidadY
            
        reboteHor: 
            mov bx, [velocidadX]
            sub [xPos], bx
            mov bx, [velocidadY]
            sub [yPos], bx
            mov colorBola, 08h
            
            call dibujarBola 
            
            jmp invertirVelocidadX
            
        invertirVelocidadX:
            neg [velocidadX]
            
            jmp animar
            
        invertirVelocidadY:
            neg [velocidadY]
            
            jmp animar
            
        intermedioVert:
            ;jmp recorrerBloques
        
            jmp reboteVert
            
        juegoPerdido:
            mov finalizado, 1
            mov it, 14
                  
            mov si, offset perdedor
            
            jmp recorrerMensaje
            
        juegoGanado:
            mov finalizado, 1
            mov it, 13
            
            mov si, offset ganador
            
            jmp recorrerMensaje
            
        intermedio:
            jmp continuar
                                
        recorrerMensaje:
            mov ah, 02h
            mov bh, 00h
            mov dh, 12
            mov dl, 15
            add dl, 12
            sub dl, [it]
            int 10h
            
            mov ah, 09h
            mov al, [si]
            mov bh, 00h
            mov bl, 0Fh
            mov cx, 1
            int 10h
            
            add si, 1
            
            sub it, 1
            
            cmp [it], 0 
            jne recorrerMensaje
            
        intermedioFin:
            jmp finMain
              
        colisionPlataforma:    
            mov bx, [yPosP]
            sub bx, [velocidadY] 
            
            cmp [yPos], bx
            jl intermedio
            
            mov bx, [yPosP]
            sub bx, [velocidadY]
            add bx, [grosor]
            
            cmp [yPos], bx
            jg intermedio
            
            mov bx, [xPosP]
            sub bx, 6
        
            cmp [xPos], bx
            jl intermedio
            
            mov bx, [xPosP]
            add bx, [largo]
            add bx, 6
        
            cmp [xPos], bx
            jg intermedio
            jmp reboteVert
            
        colisionBloques:
            mov si, offset xPosB
            mov di, offset yPosB
            mov bp, offset activados
            
            mov cx, 0
            jmp recorrerBloques
            
            ;jmp colisionPlataforma
            
        recorrerBloques:
            mov bx, [di]
            add bx, [grosorBloque]
        
            cmp [yPos], bx
            jl procesarRebote
            
            jmp siguienteBloque 
            
        procesarRebote: 
            mov bx, [si]
            sub bx, 1
            
            cmp [xPos], bx
            jl siguienteBloque
            
            mov bx, [si]
            add bx, [largoBloque]
            
            cmp [xPos], bx
            jg siguienteBloque
            
            mov bx, cx
            add bx, cx
            add bp, bx
            mov bx, 0
            cmp [bp], bx
            je intermedioCP
      
            mov bx, 0
            mov [bp], bx
            
            ;call dibujarBloques
            add bloquesRotos, 1
            add score, 1
            
            call imprimir
            
            jmp intermedioVert
            
            jmp colisionPlataforma
            
        intermedioCP:
            jmp colisionPlataforma
            
        intermedioRecorrerBloques:
            jmp recorrerBloques
            
        siguienteBloque:
            add cx, 1
            
            add si, 2
            
            cmp cx, 16
            jl recorrerBloques
            je siguienteFila
            
            cmp cx, 32
            jl recorrerBloques
            je siguienteFila
            
            cmp cx, 48
            jl recorrerBloques
            je siguienteFila
            
            cmp cx, 64
            jl recorrerBloques
            je siguienteFila
            
            cmp cx, 80
            jl recorrerBloques
            je siguienteFila
            
            cmp cx, 96
            jl intermedioRecorrerBloques
            je siguienteFila
            
            cmp cx, 112
            jl intermedioRecorrerBloques
            je siguienteFila
            
            cmp cx, 128
            jnb intermedioCP
            jmp intermedioRecorrerBloques
            
        siguienteFila:
            sub si, 32
            add di, 2
            
            jmp recorrerBloques
            
        finMain:
            mov ah, 4Ch
            int 20h
                                                    
        ret 
            
    main endp
    
end main  