-------------------------------------------------
-- CONFIGURACION VISUAL PROFESIONAL
-------------------------------------------------
display.setDefault("background", 0.07, 0.07, 0.1)

local ultimoPeso, ultimaAltura = "", ""
local uiGroup = display.newGroup()


--Circulo diseño---
local bgCircle = display.newCircle(uiGroup, display.contentCenterX, 130, 70)
bgCircle:setFillColor(0, 0, 0, 0)
bgCircle.strokeWidth = 12
bgCircle:setStrokeColor(0.15, 0.15, 0.2)

local progressRing = display.newCircle(uiGroup, display.contentCenterX, 130, 70)
progressRing:setFillColor(0, 0, 0, 0)
progressRing.strokeWidth = 12
progressRing.alpha = 0 

local resultado = display.newText({
    parent = uiGroup,
    text = "--",
    x = display.contentCenterX,
    y = 120,
    font = native.systemFontBold,
    fontSize = 38
})

local categoriaTxt = display.newText({
    parent = uiGroup,
    text = "INGRESA TUS DATOS",
    x = display.contentCenterX,
    y = 175,
    font = native.systemFont,
    fontSize = 16
})
categoriaTxt:setFillColor(0.5)

-------------------------------------------------
-- CAMPOS DE ENTRADA
-------------------------------------------------
local peso = native.newTextField(display.contentCenterX, 260, 240, 45)
peso.placeholder = "Peso (kg)"
peso.inputType = "decimal"

local altura = native.newTextField(display.contentCenterX, 320, 240, 45)
altura.placeholder = "Altura (m)"
altura.inputType = "decimal"

-------------------------------------------------
-- LÓGICA CON TODAS LAS VALIDACIONES
-------------------------------------------------
local function calcularIMC()
    -- 1. VALIDACIÓN: Evitar cálculos innecesarios (Caché)
    if peso.text == ultimoPeso and altura.text == ultimaAltura then 
        return 
    end
    
    local p = tonumber(peso.text)
    local h = tonumber(altura.text)

    -- 2. VALIDACIONES INFORMATIVAS (Entradas inválidas)
    if peso.text == "" or altura.text == "" then
        categoriaTxt.text = "Error: Faltan datos"
        categoriaTxt:setFillColor(1, 0.3, 0.3)
        return
    elseif not p or p <= 0 then
        categoriaTxt.text = "Error: Peso no válido"
        categoriaTxt:setFillColor(1, 0.3, 0.3)
        return
    elseif not h or h <= 0 then
        categoriaTxt.text = "Error: Altura no válida"
        categoriaTxt:setFillColor(1, 0.3, 0.3)
        return
    elseif h > 3 then -- Validación de escala (cm vs m)
        categoriaTxt.text = "Usa metros (ej: 1.70)"
        categoriaTxt:setFillColor(1, 1, 0)
        return
    end

    -- Si pasa las validaciones, actualizamos el estado
    ultimoPeso, ultimaAltura = peso.text, altura.text
    
    -- 3. CÁLCULO
    local imc = math.floor((p / (h * h)) * 10) / 10
    resultado.text = imc

    -- 4. CATEGORÍAS Y COLORES DINÁMICOS
    local r, g, b
    if imc < 18.5 then
        categoriaTxt.text = "BAJO PESO"; r, g, b = 0.2, 0.6, 1
    elseif imc < 25 then
        categoriaTxt.text = "SALUDABLE"; r, g, b = 0.3, 0.8, 0.4
    elseif imc < 30 then
        categoriaTxt.text = "SOBREPESO"; r, g, b = 1, 0.7, 0.2
    else
        categoriaTxt.text = "OBESIDAD"; r, g, b = 1, 0.2, 0.2
    end

    -- Aplicar color y animación al anillo
    categoriaTxt:setFillColor(r, g, b)
    progressRing.alpha = 1
    progressRing:setStrokeColor(r, g, b)
    
    -- Animación de "Pop" del resultado
    resultado.xScale, resultado.yScale = 0.5, 0.5
    transition.to(resultado, {time=400, xScale=1, yScale=1, transition=easing.outBack})
end

-------------------------------------------------
-- BOTONES Y LIMPIEZA
-------------------------------------------------
local function crearBoton(texto, y, color, accion)
    local btn = display.newRoundedRect(uiGroup, display.contentCenterX, y, 240, 50, 25)
    btn:setFillColor(unpack(color))
    local label = display.newText({parent=uiGroup, text=texto, x=btn.x, y=btn.y, font=native.systemFontBold, fontSize=18})
    btn:addEventListener("tap", accion)
end

local function limpiar()
    peso.text, altura.text = "", ""
    ultimoPeso, ultimaAltura = "", ""
    resultado.text = "--"
    progressRing.alpha = 0
    categoriaTxt.text = "INGRESA TUS DATOS"
    categoriaTxt:setFillColor(0.5)
end

crearBoton("CALCULAR", 410, {0.2, 0.5, 1}, calcularIMC)
crearBoton("LIMPIAR", 475, {0.15, 0.15, 0.2}, limpiar)